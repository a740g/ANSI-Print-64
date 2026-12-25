'-----------------------------------------------------------------------------------------------------------------------
' Unit tests for ANSIPrint (v4.0.0 backing cell grid) and SAUCE libraries
' Copyright (c) 2026 Samuel Gomes
'-----------------------------------------------------------------------------------------------------------------------

_DEFINE A-Z AS LONG
OPTION _EXPLICIT
OPTION BASE 1
'$STATIC

'$LET TEST_STRICT = TRUE
'$LET TEST_CONSOLE_ONLY = TRUE
'$INCLUDE:'Catch.bi'

'$INCLUDE:'../source/ANSIPrint.bi'
'$INCLUDE:'../source/Asc.bi'
'$INCLUDE:'../source/Pathname.bi'
'$INCLUDE:'../source/SAUCE.bi'
'$INCLUDE:'../source/String.bi'
'$INCLUDE:'../source/Time.bi'

'$INCLUDE:'../source/ANSIPrint.bm'
'$INCLUDE:'../source/Asc.bm'
'$INCLUDE:'../source/Pathname.bm'
'$INCLUDE:'../source/SAUCE.bm'
'$INCLUDE:'../source/String.bm'
'$INCLUDE:'../source/Time.bm'

''' @brief Test helper mirroring viewer raw-byte-rate frame accumulator.
''' @param elapsedMs Milliseconds elapsed since previous frame.
''' @param cps Target bytes/second (<= 0 unlimited).
''' @param byteBudget Fractional accumulator carried across frames.
''' @return Whole bytes to feed this frame.
FUNCTION __Test_CalcBytes (elapsedMs AS _UNSIGNED _INTEGER64, cps AS LONG, byteBudget AS DOUBLE) AS LONG
    IF cps <= 0 THEN
        __Test_CalcBytes = _LONG_MAX
        EXIT FUNCTION
    END IF
    DIM clampedMs AS _UNSIGNED _INTEGER64: clampedMs = elapsedMs
    IF clampedMs > 100 THEN clampedMs = 100
    byteBudget = byteBudget + (clampedMs * cps) / 1000#
    DIM wholeBytes AS LONG: wholeBytes = INT(byteBudget)
    IF wholeBytes > 0 THEN byteBudget = byteBudget - wholeBytes
    __Test_CalcBytes = wholeBytes
END FUNCTION

TEST_BEGIN_ALL

DIM canvasImg AS LONG
canvasImg = _NEWIMAGE(80 * 8, 25 * 16, 32)
TEST_REQUIRE canvasImg < _INVALID_IMAGE, "allocate 80x25 32bpp test canvas"

'-----------------------------------------------------------------------------------------------------------------------
' SAUCE multi-instance, round-trip, and metadata helpers
'-----------------------------------------------------------------------------------------------------------------------
TEST_CASE_BEGIN "SAUCE record layout, multi-instance, and helpers"
DIM uninitSauce AS SAUCE
TEST_CHECK SAUCE_GetTitle(uninitSauce) = "" _ANDALSO SAUCE_GetVersion(uninitSauce) = "" _ANDALSO SAUCE_GetFileSize(uninitSauce) = 0, "pure getters return defaults on uninitialized SAUCE"
TEST_CHECK uninitSauce.record.id <> "SAUCE", "getters do not mutate uninitialized SAUCE"

DIM sauceA AS SAUCE
DIM sauceB AS SAUCE
TEST_CHECK LEN(sauceA.record) = 128, "SAUCE binary record size is 128 bytes"

SAUCE_Initialize sauceA
SAUCE_Initialize sauceB
TEST_CHECK SAUCE_GetVersion(sauceA) = "00", "SAUCE_Initialize sets version 00"

SAUCE_SetTitle sauceA, "Title A"
SAUCE_SetAuthor sauceA, "Author A"
SAUCE_SetGroup sauceA, "Group A"
SAUCE_SetDate sauceA, "20261225"
SAUCE_SetDataType sauceA, SAUCE_DATATYPE_CHARACTER
SAUCE_SetFileType sauceA, SAUCE_FILETYPE_CHARACTER_ANSI
SAUCE_SetTypeInfo1 sauceA, 160
SAUCE_SetTypeInfo2 sauceA, 50
SAUCE_SetTypeInfo3 sauceA, 7
SAUCE_SetTypeInfo4 sauceA, 9
SAUCE_SetTypeFlags sauceA, 18 OR SAUCE_ANSIFLAG_NONBLINK
SAUCE_SetTypeInfoString sauceA, "IBM VGA50"
SAUCE_SetComment sauceA, 1, "Long comment that will be replaced"
SAUCE_SetComment sauceA, 1, "Comment A1"
TEST_CHECK SAUCE_GetComment(sauceA, 1) = "Comment A1", "shorter comment overwrite leaves no trailing bytes"
TEST_CHECK SAUCE_GetComment(sauceA, 2) = "", "out-of-range SAUCE_GetComment returns empty string"

' Verify TInfoS accepts full 22 bytes and NUL-pads shorter strings
TEST_CHECK ASC(sauceA.record.typeInfoText, 22) = 0 _ANDALSO ASC(sauceA.record.typeInfoText, 10) = 0, "TInfoS unused bytes are NUL-padded"
SAUCE_SetTypeInfoString sauceB, "1234567890123456789012"
TEST_CHECK SAUCE_GetTypeInfoString(sauceB) = "1234567890123456789012", "TInfoS preserves full 22-byte ZString"

SAUCE_SetTitle sauceB, "Title B"
SAUCE_SetAuthor sauceB, "Author B"
SAUCE_SetTypeInfo1 sauceB, 80
SAUCE_SetTypeInfo2 sauceB, 25
SAUCE_SetTypeFlags sauceB, 18

TEST_CHECK SAUCE_GetTitle(sauceA) = "Title A", "sauceA title isolated and right-trimmed"
TEST_CHECK SAUCE_GetTitle(sauceB) = "Title B", "sauceB title isolated and right-trimmed"
TEST_CHECK ANSIPrint_GetSauceIceColors(sauceA), "sauceA TFlags bit 0 enables iCE colors"
TEST_CHECK NOT ANSIPrint_GetSauceIceColors(sauceB), "sauceB TFlags bit 0=0 disables iCE colors"

DIM rawBuf AS STRING: rawBuf = "ANSI BODY"
SAUCE_Write sauceA, rawBuf
TEST_CHECK SAUCE_IsPresent(rawBuf), "SAUCE_IsPresent detects written record"
TEST_CHECK MID$(rawBuf, LEN(rawBuf) - 122, 2) = "00", "serialized SAUCE record writes ASCII version 00"

DIM readBack AS SAUCE
TEST_CHECK SAUCE_Read(rawBuf, readBack), "SAUCE_Read returns _TRUE when record exists"
TEST_CHECK SAUCE_GetVersion(readBack) = "00", "round-trip version 00"
TEST_CHECK SAUCE_GetTitle(readBack) = "Title A", "round-trip title"
TEST_CHECK SAUCE_GetAuthor(readBack) = "Author A", "round-trip author"
TEST_CHECK SAUCE_GetGroup(readBack) = "Group A", "round-trip group"
TEST_CHECK SAUCE_GetDate(readBack) = "20261225", "round-trip date"
TEST_CHECK SAUCE_GetFileSize(readBack) = 9, "round-trip fileSize"
TEST_CHECK SAUCE_GetDataType(readBack) = SAUCE_DATATYPE_CHARACTER, "round-trip dataType"
TEST_CHECK SAUCE_GetFileType(readBack) = SAUCE_FILETYPE_CHARACTER_ANSI, "round-trip fileType"
TEST_CHECK ANSIPrint_GetSauceWidth(readBack) = 160, "ANSIPrint_GetSauceWidth"
TEST_CHECK ANSIPrint_GetSauceHeight(readBack) = 50, "ANSIPrint_GetSauceHeight"
TEST_CHECK ANSIPrint_GetSauceFontHeight(readBack) = 8, "ANSIPrint_GetSauceFontHeight for IBM VGA50"
TEST_CHECK ANSIPrint_GetSauceIceColors(readBack), "ANSIPrint_GetSauceIceColors round-trip"
TEST_CHECK SAUCE_GetCommentLines(readBack) = 1, "round-trip commentLines"
TEST_CHECK SAUCE_GetComment(readBack, 1) = "Comment A1", "round-trip comment line 1"

SAUCE_ClearComments readBack
TEST_CHECK SAUCE_GetCommentLines(readBack) = 0 _ANDALSO LEN(readBack.comments) = 0, "SAUCE_ClearComments resets comments"

' Stale/unaligned comments are synced on write
readBack.comments = "short note"
readBack.record.commentLines = 9
DIM syncBuf AS STRING: syncBuf = "X"
SAUCE_Write readBack, syncBuf
DIM syncRead AS SAUCE
TEST_CHECK SAUCE_Read(syncBuf, syncRead) _ANDALSO SAUCE_GetCommentLines(syncRead) = 1 _ANDALSO SAUCE_GetComment(syncRead, 1) = "short note", "SAUCE_Write syncs commentLines and pads partial line"

SAUCE_Remove rawBuf
TEST_CHECK NOT SAUCE_IsPresent(rawBuf), "SAUCE_Remove strips record"
TEST_CHECK rawBuf = "ANSI BODY", "SAUCE_Remove restores body"

' SAUCE_Remove must not eat the last data byte when no 0x1A EOF byte precedes SAUCE
DIM noEofBuf AS STRING: noEofBuf = "ABCD" + "SAUCE00" + SPACE$(121)
SAUCE_Remove noEofBuf
TEST_CHECK noEofBuf = "ABCD", "SAUCE_Remove preserves body without EOF byte"
TEST_CHECK NOT SAUCE_Read(noEofBuf, readBack), "SAUCE_Read returns _FALSE when absent"

' Real quirky demos: MQ-1984.ANS (no EOF, space-padded TInfoS) and ROY-EYES.ANS (version 00h 00h)
IF _FILEEXISTS("../demos/MQ-1984.ANS") THEN
    DIM mqBuf AS STRING: mqBuf = _READFILE$("../demos/MQ-1984.ANS")
    DIM mqSauce AS SAUCE
    TEST_CHECK SAUCE_Read(mqBuf, mqSauce), "MQ-1984.ANS SAUCE read"
    TEST_CHECK SAUCE_GetTitle(mqSauce) = "1984", "MQ-1984.ANS trims spaces and trailing NULs"
    TEST_CHECK SAUCE_GetTypeInfoString(mqSauce) = "", "MQ-1984.ANS trims space-padded TInfoS"
END IF
IF _FILEEXISTS("../demos/ROY-EYES.ANS") THEN
    DIM royBuf AS STRING: royBuf = _READFILE$("../demos/ROY-EYES.ANS")
    DIM roySauce AS SAUCE
    TEST_CHECK SAUCE_Read(royBuf, roySauce) _ANDALSO SAUCE_GetTitle(roySauce) = "Eyes", "ROY-EYES.ANS NUL-terminated title read"
END IF
TEST_CASE_END

'-----------------------------------------------------------------------------------------------------------------------
' Multi-instance isolation, resize preservation, and dynamic scrollback
'-----------------------------------------------------------------------------------------------------------------------
TEST_CASE_BEGIN "ANSIPrint multi-instance, resize, and scrollback"
DIM emu1 AS ANSIPrint
DIM emu2 AS ANSIPrint
DIM cell AS ANSIPrint_Cell

ANSIPrint_Create emu1, 80, 25
ANSIPrint_Create emu2, 40, 10
ANSIPrint_SetMusicEnabled emu1, _FALSE
ANSIPrint_SetMusicEnabled emu2, _FALSE

TEST_CHECK ANSIPrint_IsIceColors(emu1), "default iceColors is ON"
TEST_CHECK NOT ANSIPrint_IsMusicEnabled(emu1), "musicEnabled toggled OFF"
TEST_CHECK ANSIPrint_GetWidth(emu1) = 80 _ANDALSO ANSIPrint_GetHeight(emu1) = 25, "emu1 dimensions"
TEST_CHECK ANSIPrint_GetWidth(emu2) = 40 _ANDALSO ANSIPrint_GetHeight(emu2) = 10, "emu2 dimensions"

DIM ok AS _BYTE
ok = ANSIPrint_Write(emu1, _CHR_ESC + "[3")
ok = ANSIPrint_Write(emu2, _CHR_ESC + "[42;1")
ok = ANSIPrint_Write(emu1, "1mR")
ok = ANSIPrint_Write(emu2, "mG")
ANSIPrint_GetCell emu1, 1, 1, cell
TEST_CHECK cell.ch = ASC("R") _ANDALSO cell.fgColor = 1 _ANDALSO (cell.attrs AND ANSIPRINT_ATTR_BOLD) = 0, "emu1 cell isolated"
ANSIPrint_GetCell emu2, 1, 1, cell
TEST_CHECK cell.ch = ASC("G") _ANDALSO cell.bgColor = 2 _ANDALSO (cell.attrs AND ANSIPRINT_ATTR_BOLD) <> 0, "emu2 cell isolated"

' 64 semicolon-separated SGR params
DIM manyArgs AS STRING: manyArgs = _CHR_ESC + "["
DIM argRep AS LONG
FOR argRep = 1 TO 63
    manyArgs = manyArgs + "0;"
NEXT argRep
manyArgs = manyArgs + "34mB"
ok = ANSIPrint_Write(emu1, manyArgs)
ANSIPrint_GetCell emu1, 2, 1, cell
TEST_CHECK ok _ANDALSO emu1.argIndex = 64 _ANDALSO cell.fgColor = 4 _ANDALSO cell.ch = ASC("B"), "64-arg CSI grows cleanly"

' Resize preserves overlapping content
ANSIPrint_Resize emu1, 100, 30
TEST_CHECK ANSIPrint_GetWidth(emu1) = 100 _ANDALSO ANSIPrint_GetHeight(emu1) = 30, "resize updates dimensions"
TEST_CHECK LEFT$(ANSIPrint_GetRowText(emu1, 1), 2) = "RB", "resize preserves overlapping cells"
TEST_CHECK LEN(ANSIPrint_GetRowText(emu1, 1)) = 100, "GetRowText matches grid width"

' Dynamic scrollback growth (> 64 rows) and mixed-width rows after resize
DIM sEmu AS ANSIPrint
ANSIPrint_Create sEmu, 10, 3
ANSIPrint_SetMusicEnabled sEmu, _FALSE
DIM li AS LONG
FOR li = 1 TO 80
    ok = ANSIPrint_Write(sEmu, "L" + _TOSTR$(li) + _STR_CRLF)
NEXT li
TEST_CHECK ANSIPrint_GetScrollbackCount(sEmu) = 78, "unlimited scrollback grows past 64 rows"
ANSIPrint_GetScrollbackCell sEmu, 1, 1, cell
TEST_CHECK cell.ch = ASC("L"), "oldest scrollback row intact"
ANSIPrint_Resize sEmu, 20, 3
ok = ANSIPrint_Write(sEmu, _STR_CRLF + "W20" + _STR_CRLF)
ANSIPrint_GetScrollbackCell sEmu, 1, 2, cell
TEST_CHECK cell.ch = ASC("1"), "mixed-width old scrollback row preserved"

' Finite scrollback limit evicts oldest rows
ANSIPrint_SetScrollbackLimit sEmu, 5
ok = ANSIPrint_Write(sEmu, "END" + _STR_CRLF)
TEST_CHECK ANSIPrint_GetScrollbackCount(sEmu) = 5, "scrollbackLimit evicts oldest rows"

' scrollEnabled = _FALSE clamps linefeeds at scrollBottom without scrolling
ANSIPrint_SetScrollEnabled sEmu, _FALSE
ok = ANSIPrint_Write(sEmu, _CHR_ESC + "[1;1HTOP" + _CHR_ESC + "[3;1H" + _STR_CRLF + _STR_CRLF + _STR_CRLF + "Z")
TEST_CHECK ANSIPrint_GetScrollbackCount(sEmu) = 5, "scrollEnabled OFF prevents scrollback push"
TEST_CHECK LEFT$(ANSIPrint_GetRowText(sEmu, 1), 3) = "TOP", "scrollEnabled OFF preserves top row"
TEST_CHECK ANSIPrint_GetCursorRow(sEmu) = 3 _ANDALSO LEFT$(ANSIPrint_GetRowText(sEmu, 3), 1) = "Z", "scrollEnabled OFF clamps cursor at bottom row"

' Reset preserves dimensions, musicEnabled, scrollEnabled, and scrollbackLimit
ANSIPrint_Reset sEmu
TEST_CHECK ANSIPrint_GetWidth(sEmu) = 20 _ANDALSO ANSIPrint_GetScrollbackCount(sEmu) = 0, "reset clears scrollback and keeps size"
TEST_CHECK NOT ANSIPrint_IsMusicEnabled(sEmu) _ANDALSO (NOT sEmu.scrollEnabled) _ANDALSO sEmu.scrollbackLimit = 5, "reset keeps musicEnabled, scrollEnabled, and scrollbackLimit"

' LD-TFGS.ANS renders frames 50..103 without scrolling rows 1..23 away when scrollEnabled = _FALSE
IF _FILEEXISTS("../demos/LD-TFGS.ANS") THEN
    DIM ldBuf AS STRING: ldBuf = _READFILE$("../demos/LD-TFGS.ANS")
    DIM ldEmu AS ANSIPrint
    ANSIPrint_Create ldEmu, 80, 25
    ANSIPrint_SetMusicEnabled ldEmu, _FALSE
    ANSIPrint_SetScrollEnabled ldEmu, _FALSE
    ok = ANSIPrint_Write(ldEmu, ldBuf)
    TEST_CHECK ANSIPrint_GetScrollbackCount(ldEmu) = 0, "LD-TFGS.ANS with scrollEnabled OFF records 0 scrollback rows"
END IF

' EOF (SUB) stops cleanly and leaves other instance untouched
ok = ANSIPrint_Write(emu1, _CHR_SUB + "X")
TEST_CHECK NOT ok, "emu1 stops at SUB"
TEST_CHECK NOT ANSIPrint_WriteByte(emu1, ASC("Z")), "emu1 stays in END state"
TEST_CHECK ANSIPrint_Write(emu2, "Y"), "emu2 unaffected by emu1 SUB"
TEST_CASE_END

'-----------------------------------------------------------------------------------------------------------------------
' Deferred wrap, control characters, and tab stops
'-----------------------------------------------------------------------------------------------------------------------
TEST_CASE_BEGIN "Deferred wrap, control chars, and tab stops"
DIM wEmu AS ANSIPrint
DIM wCell AS ANSIPrint_Cell
ANSIPrint_Create wEmu, 80, 25
ANSIPrint_SetMusicEnabled wEmu, _FALSE

' 80 chars on row 25 must NOT prematurely scroll
ok = ANSIPrint_Write(wEmu, _CHR_ESC + "[25;1H" + STRING$(80, "Z"))
TEST_CHECK ANSIPrint_GetScrollbackCount(wEmu) = 0, "col 80 row 25 does not scroll prematurely"
TEST_CHECK ANSIPrint_GetCursorRow(wEmu) = 25 _ANDALSO ANSIPrint_GetCursorColumn(wEmu) = 80, "cursor parked at (80,25) pendingWrap"
TEST_CHECK wEmu.pendingWrap, "pendingWrap is set at right margin"

' 80 chars + CRLF + B puts B at (1, 2), cursor at (2, 2)
ANSIPrint_Clear wEmu
ok = ANSIPrint_Write(wEmu, STRING$(80, "A") + _STR_CRLF + "B")
TEST_CHECK ANSIPrint_GetCursorRow(wEmu) = 2 _ANDALSO ANSIPrint_GetCursorColumn(wEmu) = 2, "80-col + CRLF + B -> (2,2)"
ANSIPrint_GetCell wEmu, 1, 2, wCell
TEST_CHECK wCell.ch = ASC("B"), "B stored at (1,2)"

' 80 chars + B wraps directly to (1, 2), cursor at (2, 2)
ANSIPrint_Clear wEmu
ok = ANSIPrint_Write(wEmu, STRING$(80, "A") + "B")
TEST_CHECK ANSIPrint_GetCursorRow(wEmu) = 2 _ANDALSO ANSIPrint_GetCursorColumn(wEmu) = 2, "80-col + B wraps to (2,2)"

' 80 chars + SGR color change + B wraps cleanly to (1, 2) without overwriting col 80
ANSIPrint_Clear wEmu
ok = ANSIPrint_Write(wEmu, STRING$(80, "A") + _CHR_ESC + "[31mB")
ANSIPrint_GetCell wEmu, 80, 1, wCell
TEST_CHECK wCell.ch = ASC("A"), "SGR after col 80 preserves col 80 cell"
ANSIPrint_GetCell wEmu, 1, 2, wCell
TEST_CHECK wCell.ch = ASC("B") _ANDALSO wCell.fgColor = 1, "SGR after col 80 wraps B to (1,2) in red"

' AUTO wrap flushes pendingWrap before relative CSI cursor moves (DOS ANSI.SYS compatibility)
ANSIPrint_Clear wEmu
ok = ANSIPrint_Write(wEmu, STRING$(80, "A") + _CHR_ESC + "[3CX")
ANSIPrint_GetCell wEmu, 4, 2, wCell
TEST_CHECK wCell.ch = ASC("X"), "AUTO wrap flushes pendingWrap before CUF"

' Strict VT100 wrap cancels pendingWrap on CUF and preserves on SCP
ANSIPrint_SetWrapMode wEmu, ANSIPRINT_WRAP_VT100
ANSIPrint_Clear wEmu
ok = ANSIPrint_Write(wEmu, STRING$(80, "A") + _CHR_ESC + "[3CY")
ANSIPrint_GetCell wEmu, 80, 1, wCell
TEST_CHECK wCell.ch = ASC("Y"), "VT100 wrap mode keeps CUF at col 80"
ANSIPrint_SetWrapMode wEmu, ANSIPRINT_WRAP_AUTO

' autoWrap off clamps at col 80
ANSIPrint_Clear wEmu
ok = ANSIPrint_Write(wEmu, _CHR_ESC + "[1;79H" + _CHR_ESC + "[?7lABC")
TEST_CHECK ANSIPrint_GetCursorRow(wEmu) = 1 _ANDALSO ANSIPrint_GetCursorColumn(wEmu) = 80, "autoWrap off holds col 80"
ANSIPrint_GetCell wEmu, 80, 1, wCell
TEST_CHECK wCell.ch = ASC("C"), "last char overwrites col 80"

' Control chars stored literally as CP437 glyphs
ANSIPrint_Clear wEmu
ok = ANSIPrint_Write(wEmu, _CHR_ESC + "[?7h" + _CHR_ESC + "[5;10H" + CHR$(29) + CHR$(11) + CHR$(0) + CHR$(15) + CHR$(22) + CHR$(30) + CHR$(31))
TEST_CHECK ANSIPrint_GetCursorRow(wEmu) = 5 _ANDALSO ANSIPrint_GetCursorColumn(wEmu) = 17, "low CP437 glyphs advance 7 cols"
ANSIPrint_GetCell wEmu, 10, 5, wCell: TEST_CHECK wCell.ch = 29, "GS stored as 29"
ANSIPrint_GetCell wEmu, 11, 5, wCell: TEST_CHECK wCell.ch = 11, "VT stored as 11"
ANSIPrint_GetCell wEmu, 12, 5, wCell: TEST_CHECK wCell.ch = 0, "NUL stored as 0"

' Tabs, HTS, TBC, CHT, CBT
ANSIPrint_Clear wEmu
ok = ANSIPrint_Write(wEmu, _CHR_ESC + "[1;1H" + CHR$(9))
TEST_CHECK ANSIPrint_GetCursorColumn(wEmu) = 9, "HT from 1 -> 9"
ok = ANSIPrint_Write(wEmu, _CHR_ESC + "[3g" + _CHR_ESC + "[1;5H" + _CHR_ESC + "H" + _CHR_ESC + "[1;1H" + _CHR_ESC + "[I")
TEST_CHECK ANSIPrint_GetCursorColumn(wEmu) = 5, "TBC 3 + HTS col 5 + CHT -> 5"
ok = ANSIPrint_Write(wEmu, _CHR_ESC + "[1;12H" + _CHR_ESC + "[Z")
TEST_CHECK ANSIPrint_GetCursorColumn(wEmu) = 5, "CBT -> 5"
ok = ANSIPrint_Write(wEmu, _CHR_ESC + "[0g" + _CHR_ESC + "[1;1H" + _CHR_ESC + "[I")
TEST_CHECK ANSIPrint_GetCursorColumn(wEmu) = 80, "TBC 0 clears col 5 stop -> 80"
TEST_CASE_END

'-----------------------------------------------------------------------------------------------------------------------
' Cursor movement, editing, scroll regions, alt screen, DECSC/DECSR, DECSTR, DECSCUSR
'-----------------------------------------------------------------------------------------------------------------------
TEST_CASE_BEGIN "Cursor ops, editing, DECSTBM, alt screen, and modes"
DIM cEmu AS ANSIPrint
ANSIPrint_Create cEmu, 20, 6
ANSIPrint_SetMusicEnabled cEmu, _FALSE

' Saturation without overflow
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[999999999999999C")
TEST_CHECK ANSIPrint_GetCursorColumn(cEmu) = 20, "CUF saturates at right edge"

' HPA, HPR, VPA, VPR, CNL, CPL, IND, NEL, RI
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[3`")
TEST_CHECK ANSIPrint_GetCursorColumn(cEmu) = 3, "HPA sets col 3"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[4a")
TEST_CHECK ANSIPrint_GetCursorColumn(cEmu) = 7, "HPR advances to 7"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[4d")
TEST_CHECK ANSIPrint_GetCursorRow(cEmu) = 4, "VPA sets row 4"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[1e")
TEST_CHECK ANSIPrint_GetCursorRow(cEmu) = 5, "VPR advances to 5"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[2F")
TEST_CHECK ANSIPrint_GetCursorRow(cEmu) = 3 _ANDALSO ANSIPrint_GetCursorColumn(cEmu) = 1, "CPL moves up 2 col 1"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[2E")
TEST_CHECK ANSIPrint_GetCursorRow(cEmu) = 5 _ANDALSO ANSIPrint_GetCursorColumn(cEmu) = 1, "CNL moves down 2 col 1"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "M")
TEST_CHECK ANSIPrint_GetCursorRow(cEmu) = 4, "RI moves up 1"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "D")
TEST_CHECK ANSIPrint_GetCursorRow(cEmu) = 5, "IND moves down 1"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[3C" + _CHR_ESC + "E")
TEST_CHECK ANSIPrint_GetCursorRow(cEmu) = 6 _ANDALSO ANSIPrint_GetCursorColumn(cEmu) = 1, "NEL moves down 1 col 1"

' ICH, DCH, ECH
ANSIPrint_Clear cEmu
ok = ANSIPrint_Write(cEmu, "ABCDE" + _CHR_ESC + "[1;2H" + _CHR_ESC + "[2@")
TEST_CHECK LEFT$(ANSIPrint_GetRowText(cEmu, 1), 7) = "A  BCDE", "ICH inserts 2 blanks"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[2P")
TEST_CHECK LEFT$(ANSIPrint_GetRowText(cEmu, 1), 5) = "ABCDE", "DCH deletes 2 chars"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[44m" + _CHR_ESC + "[2X")
TEST_CHECK LEFT$(ANSIPrint_GetRowText(cEmu, 1), 5) = "A  DE", "ECH erases 2 chars in place"
DIM eCell AS ANSIPrint_Cell
ANSIPrint_GetCell cEmu, 2, 1, eCell
TEST_CHECK eCell.bgColor = 4, "ECH uses active blue background"

' DECSTBM scroll region, IL, DL, SU, SD
ANSIPrint_Reset cEmu
ok = ANSIPrint_Write(cEmu, "R1" + _STR_CRLF + "R2" + _STR_CRLF + "R3" + _STR_CRLF + "R4" + _STR_CRLF + "R5" + _STR_CRLF + "R6")
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[2;4r" + _CHR_ESC + "[4;1H" + CHR$(10))
TEST_CHECK LEFT$(ANSIPrint_GetRowText(cEmu, 1), 2) = "R1", "DECSTBM preserves row 1"
TEST_CHECK LEFT$(ANSIPrint_GetRowText(cEmu, 2), 2) = "R3", "DECSTBM scrolls row 3 -> 2"
TEST_CHECK LEFT$(ANSIPrint_GetRowText(cEmu, 3), 2) = "R4", "DECSTBM scrolls row 4 -> 3"
TEST_CHECK LEFT$(ANSIPrint_GetRowText(cEmu, 4), 2) = "  ", "DECSTBM clears row 4"
TEST_CHECK LEFT$(ANSIPrint_GetRowText(cEmu, 5), 2) = "R5", "DECSTBM preserves row 5"
TEST_CHECK ANSIPrint_GetScrollbackCount(cEmu) = 0, "DECSTBM top>1 does not push scrollback"

ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[2;1H" + _CHR_ESC + "[1L")
TEST_CHECK LEFT$(ANSIPrint_GetRowText(cEmu, 3), 2) = "R3", "IL pushes row 2 down to 3"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[1M")
TEST_CHECK LEFT$(ANSIPrint_GetRowText(cEmu, 2), 2) = "R3", "DL pulls row 3 back to 2"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[1S")
TEST_CHECK LEFT$(ANSIPrint_GetRowText(cEmu, 2), 2) = "R4", "SU scrolls region up"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[1T")
TEST_CHECK LEFT$(ANSIPrint_GetRowText(cEmu, 3), 2) = "R4", "SD scrolls region down"

' ED 0..3 and EL 0..2
ANSIPrint_Reset cEmu
ok = ANSIPrint_Write(cEmu, "12345" + _STR_CRLF + "67890" + _CHR_ESC + "[2;3H" + _CHR_ESC + "[1K")
TEST_CHECK LEFT$(ANSIPrint_GetRowText(cEmu, 2), 5) = "   90", "EL 1 clears bol..cursor"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[0K")
TEST_CHECK LEFT$(ANSIPrint_GetRowText(cEmu, 2), 5) = "     ", "EL 0 clears cursor..eol"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[1;3H" + _CHR_ESC + "[2K")
TEST_CHECK LEFT$(ANSIPrint_GetRowText(cEmu, 1), 5) = "     ", "EL 2 clears line"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[1;1H" + "TOP" + _CHR_ESC + "[6;1H" + "BOT" + CHR$(10))
TEST_CHECK ANSIPrint_GetScrollbackCount(cEmu) = 1, "scrollback populated before ED 3"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[3J")
TEST_CHECK ANSIPrint_GetScrollbackCount(cEmu) = 0, "ED 3 clears scrollback"

' Alt screen (?1049 and ?47)
ANSIPrint_Reset cEmu
ok = ANSIPrint_Write(cEmu, "MAIN" + _CHR_ESC + "[?1049h" + "ALT")
TEST_CHECK LEFT$(ANSIPrint_GetRowText(cEmu, 1), 4) = "ALT ", "?1049h switches to clean alt buffer"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[?1049l")
TEST_CHECK LEFT$(ANSIPrint_GetRowText(cEmu, 1), 4) = "MAIN", "?1049l restores main buffer"

' DECSC/DECSR full state save/restore
ANSIPrint_Reset cEmu
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[2;4H" + _CHR_ESC + "[32;1;4m" + _CHR_ESC + "[?7l" + _CHR_ESC + "7")
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[5;10H" + _CHR_ESC + "[0m" + _CHR_ESC + "[?7h" + _CHR_ESC + "8X")
TEST_CHECK ANSIPrint_GetCursorRow(cEmu) = 2 _ANDALSO ANSIPrint_GetCursorColumn(cEmu) = 5, "DECSR restores position"
TEST_CHECK NOT cEmu.autoWrap, "DECSR restores autoWrap"
ANSIPrint_GetCell cEmu, 4, 2, eCell
TEST_CHECK eCell.fgColor = 2 _ANDALSO (eCell.attrs AND ANSIPRINT_ATTR_BOLD) <> 0 _ANDALSO (eCell.attrs AND ANSIPRINT_ATTR_UNDERLINE) <> 0, "DECSR restores attrs and colors"

' Multi-param DECSET/DECRST, DECSCUSR space intermediate, DECSTR, RIS
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[?25;12l")
TEST_CHECK (NOT cEmu.cursorVisible) _ANDALSO (NOT cEmu.cursorBlink), "multi-param DECRST ?25;12l"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[2q")
TEST_CHECK cEmu.cursorShape = ANSIPRINT_CURSOR_DEFAULT, "CSI 2 q without space ignored"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[2 q")
TEST_CHECK cEmu.cursorShape = ANSIPRINT_CURSOR_BLOCK _ANDALSO (NOT cEmu.cursorBlink), "DECSCUSR 2 SP q sets steady block"
ok = ANSIPrint_Write(cEmu, _CHR_ESC + "[!p")
TEST_CHECK cEmu.cursorVisible _ANDALSO cEmu.autoWrap _ANDALSO cEmu.fgColor = 7, "DECSTR soft-resets modes and SGR"

' Public setters for auto-wrap and cursor shape
ANSIPrint_SetAutoWrap cEmu, _FALSE
TEST_CHECK NOT cEmu.autoWrap, "ANSIPrint_SetAutoWrap disables auto-wrap"
ANSIPrint_SetAutoWrap cEmu, _TRUE
TEST_CHECK cEmu.autoWrap, "ANSIPrint_SetAutoWrap enables auto-wrap"
ANSIPrint_SetCursorShape cEmu, ANSIPRINT_CURSOR_BLOCK
TEST_CHECK cEmu.cursorShape = ANSIPRINT_CURSOR_BLOCK, "ANSIPrint_SetCursorShape sets BLOCK"
ANSIPrint_SetCursorShape cEmu, 99
TEST_CHECK cEmu.cursorShape = ANSIPRINT_CURSOR_DEFAULT, "ANSIPrint_SetCursorShape normalizes invalid shape"
TEST_CASE_END

'-----------------------------------------------------------------------------------------------------------------------
' SGR colon/semicolon colors, all attrs, PabloDraw, iCE toggle, OSC/DCS/DSR/DA/KKR
'-----------------------------------------------------------------------------------------------------------------------
TEST_CASE_BEGIN "SGR attributes, colon syntax, OSC, DSR, DA, and KKR"
DIM sgrEmu AS ANSIPrint
DIM sCell AS ANSIPrint_Cell
ANSIPrint_Create sgrEmu, 40, 10
ANSIPrint_SetMusicEnabled sgrEmu, _FALSE

' Semicolon + colon RGB & 256-color
ok = ANSIPrint_Write(sgrEmu, _CHR_ESC + "[38:2::10:20:30;48:5:201mA")
ANSIPrint_GetCell sgrEmu, 1, 1, sCell
TEST_CHECK sCell.fgMode = ANSIPRINT_COLOR_RGB _ANDALSO sCell.fgColor = _RGB32(10, 20, 30), "colon 38:2::R:G:B"
TEST_CHECK sCell.bgMode = ANSIPRINT_COLOR_PALETTE256 _ANDALSO sCell.bgColor = 201, "colon 48:5:N"

ok = ANSIPrint_Write(sgrEmu, _CHR_ESC + "[38;2;40;50;60;48;2;70;80;90mB")
ANSIPrint_GetCell sgrEmu, 2, 1, sCell
TEST_CHECK sCell.fgColor = _RGB32(40, 50, 60) _ANDALSO sCell.bgColor = _RGB32(70, 80, 90), "semicolon 38;2 / 48;2"

' All attribute bits on and off
ok = ANSIPrint_Write(sgrEmu, _CHR_ESC + "[0;1;3;4;5;7;8;9mC")
ANSIPrint_GetCell sgrEmu, 3, 1, sCell
DIM wantAttrs AS _UNSIGNED _BYTE
wantAttrs = ANSIPRINT_ATTR_BOLD OR ANSIPRINT_ATTR_ITALIC OR ANSIPRINT_ATTR_UNDERLINE OR ANSIPRINT_ATTR_BLINK OR ANSIPRINT_ATTR_INVERT OR ANSIPRINT_ATTR_CONCEAL OR ANSIPRINT_ATTR_STRIKE
TEST_CHECK sCell.attrs = wantAttrs, "SGR sets all attribute bits"

ok = ANSIPrint_Write(sgrEmu, _CHR_ESC + "[2;23;24;25;27;28;29mD")
ANSIPrint_GetCell sgrEmu, 4, 1, sCell
TEST_CHECK sCell.attrs = ANSIPRINT_ATTR_DIM, "SGR 2/23/24/25/27/28/29 clear bits and set DIM"

' PabloDraw 24bpp and ?33h/l
ok = ANSIPrint_Write(sgrEmu, _CHR_ESC + "[1;11;22;33t" + _CHR_ESC + "[0;44;55;66tP")
ANSIPrint_GetCell sgrEmu, 5, 1, sCell
TEST_CHECK sCell.fgColor = _RGB32(11, 22, 33) _ANDALSO sCell.bgColor = _RGB32(44, 55, 66), "PabloDraw 24bpp"
ok = ANSIPrint_Write(sgrEmu, _CHR_ESC + "[?33l")
TEST_CHECK NOT ANSIPrint_IsIceColors(sgrEmu), "CSI ?33l disables iCE colors"
ok = ANSIPrint_Write(sgrEmu, _CHR_ESC + "[?33h")
TEST_CHECK ANSIPrint_IsIceColors(sgrEmu), "CSI ?33h enables iCE colors"

' OSC 0/2 (BEL and ST), DCS/SOS/PM/APC, DSR, DA, KKR
ok = ANSIPrint_Write(sgrEmu, _CHR_ESC + "]0;Title BEL" + CHR$(7))
TEST_CHECK ANSIPrint_GetWindowTitle(sgrEmu) = "Title BEL", "OSC 0 BEL sets window title"
ok = ANSIPrint_Write(sgrEmu, _CHR_ESC + "]2;Title ST" + _CHR_ESC + "\")
TEST_CHECK ANSIPrint_GetWindowTitle(sgrEmu) = "Title ST", "OSC 2 ST sets window title"
ok = ANSIPrint_Write(sgrEmu, _CHR_ESC + "Pignored" + _CHR_ESC + "\" + _CHR_ESC + "Xsos" + _CHR_ESC + "\" + _CHR_ESC + "^pm" + _CHR_ESC + "\" + _CHR_ESC + "_apc" + _CHR_ESC + "\" + _CHR_ESC + "[0;68;" + CHR$(34) + "dir" + CHR$(34) + "p")
TEST_CHECK ANSIPrint_Write(sgrEmu, _CHR_ESC + "[3;7H" + _CHR_ESC + "[5n" + _CHR_ESC + "[6n" + _CHR_ESC + "[c"), "DSR and DA requests"
TEST_CHECK ANSIPrint_GetResponse(sgrEmu) = _CHR_ESC + "[0n" + _CHR_ESC + "[3;7R" + _CHR_ESC + "[?1;2c", "DSR 5, CPR 6, and DA responses"
TEST_CHECK ANSIPrint_GetResponse(sgrEmu) = "", "GetResponse drains buffer"
TEST_CASE_END

'-----------------------------------------------------------------------------------------------------------------------
' ANSI Music disambiguation and MML sanitizer
'-----------------------------------------------------------------------------------------------------------------------
TEST_CASE_BEGIN "ANSI Music disambiguation and MML sanitizer"
DIM mEmu AS ANSIPrint
ANSIPrint_Create mEmu, 20, 5
ANSIPrint_SetMusicEnabled mEmu, _FALSE

ok = ANSIPrint_Write(mEmu, "R1" + _STR_CRLF + "R2" + _STR_CRLF + "R3")
ok = ANSIPrint_Write(mEmu, _CHR_ESC + "[1;1H" + _CHR_ESC + "[MNT150L2O3C" + CHR$(14) + "OK")
TEST_CHECK ANSIPrint_GetMusicBuffer(mEmu) = "NT150L2O3C", "ESC[MNT...SO captures musicBuffer"
TEST_CHECK LEFT$(ANSIPrint_GetRowText(mEmu, 1), 2) = "OK", "ESC[M music does not delete line"
TEST_CHECK LEFT$(ANSIPrint_GetRowText(mEmu, 2), 2) = "R2", "row 2 preserved after music"

' ESC[MX must execute DL 1 and re-process 'X' as text
ok = ANSIPrint_Write(mEmu, _CHR_ESC + "[1;1H" + _CHR_ESC + "[MX")
TEST_CHECK LEFT$(ANSIPrint_GetRowText(mEmu, 1), 2) = "X2", "ESC[MX executes DL 1 and emits X"

' ESC[2M must execute DL 2
ok = ANSIPrint_Write(mEmu, _CHR_ESC + "[1;1H" + _CHR_ESC + "[2M")
TEST_CHECK LEFT$(ANSIPrint_GetRowText(mEmu, 1), 2) = "  ", "ESC[2M executes DL 2"

' Sanitizer tests
TEST_CHECK __ANSIPrint_SanitizeMML("t150l2o3c") = "MBT150L2O3C", "defaults to MB and uppercases"
TEST_CHECK __ANSIPrint_SanitizeMML("MFT999O9L99N99C.D") = "MFT255O6L64N84C.D", "preserves MF and clamps args"
TEST_CHECK __ANSIPrint_SanitizeMML("X=V$Z@QVS.C") = "MBC", "strips unsafe QB64 extensions and dangling dot"
TEST_CHECK __ANSIPrint_SanitizeMML("MBMNT120L4A#.B-.P4.") = "MBMNT120L4A#.B-.P4.", "preserves valid accidentals, dots, and rests"
TEST_CHECK __ANSIPrint_SanitizeMML("T120O3.") = "", "no playable notes returns empty"
TEST_CASE_END

'-----------------------------------------------------------------------------------------------------------------------
' Graphics pixel rendering (32bpp) and SCREEN 0 rendering
'-----------------------------------------------------------------------------------------------------------------------
TEST_CASE_BEGIN "32bpp and SCREEN 0 rendering"
DIM rEmu AS ANSIPrint
ANSIPrint_Create rEmu, 10, 4
ANSIPrint_SetMusicEnabled rEmu, _FALSE
ANSIPrint_SetCursorVisible rEmu, _FALSE
ANSIPrint_SetIceColors rEmu, _FALSE

' Cell (1,1): red block, (2,1): dim gray block, (3,1): underlined A, (4,1): strikethrough A, (5,1): concealed A, (6,1): blinking block
ok = ANSIPrint_Write(rEmu, _CHR_ESC + "[31m" + CHR$(219) + _CHR_ESC + "[0;2;37m" + CHR$(219) + _CHR_ESC + "[0;4;37mA" + _CHR_ESC + "[0;9;37mA" + _CHR_ESC + "[0;8;37;44mA" + _CHR_ESC + "[0;5;32;44m" + CHR$(219))
' Push row 1 to scrollback by emitting 4 newlines
ok = ANSIPrint_Write(rEmu, _STR_CRLF + _STR_CRLF + _STR_CRLF + _STR_CRLF + "BOT")

DIM tinyGfx AS LONG: tinyGfx = _NEWIMAGE(80, 64, 32)
_DEST tinyGfx
_FONT 16
_PRINTMODE _FILLBACKGROUND
COLOR _RGB32(12, 34, 56), _RGB32(65, 43, 21)

' Render with scrollback row visible at screen row 1 (viewTopRow = 0)
ANSIPrint_Render rEmu, tinyGfx, 1, 0
TEST_CHECK _DEST = tinyGfx, "ANSIPrint_Render restores caller _DEST"
TEST_CHECK _PRINTMODE = 3, "ANSIPrint_Render restores caller _PRINTMODE"
_SOURCE tinyGfx
TEST_CHECK POINT(2, 2) = _RGB32(170, 0, 0), "solid red block rendered"
TEST_CHECK POINT(10, 2) = _RGB32(85, 85, 85), "SGR 2 dim halves intensity"
TEST_CHECK POINT(20, 15) = _RGB32(170, 170, 170), "SGR 4 underline drawn on bottom row"
TEST_CHECK POINT(28, 8) = _RGB32(170, 170, 170), "SGR 9 strikethrough drawn at mid row"
TEST_CHECK POINT(36, 8) = _RGB32(0, 0, 170), "SGR 8 conceal hides text with bg"
TEST_CHECK POINT(42, 2) = _RGB32(0, 170, 0), "blink ON phase shows fg"

' Toggle blinkPhase OFF -> blinking cell hides behind bg
rEmu.blinkPhase = _FALSE
ANSIPrint_Invalidate rEmu
ANSIPrint_Render rEmu, tinyGfx, 1, 0
TEST_CHECK POINT(42, 2) = _RGB32(0, 0, 170), "blink OFF phase hides fg behind bg"

' Horizontal viewport offset shifts column 2 to column 1
ANSIPrint_Render rEmu, tinyGfx, 2, 0
TEST_CHECK POINT(2, 2) = _RGB32(85, 85, 85), "horizontal viewport shifts col 2 to x=0"

' Software cursor draw and erase
ANSIPrint_SetCursorVisible rEmu, _TRUE
ANSIPrint_SetCursorBlink rEmu, _FALSE
rEmu.cursorShape = ANSIPRINT_CURSOR_UNDERLINE
ANSIPrint_Render rEmu, tinyGfx, 1, 1
TEST_CHECK POINT(26, 62) = _RGB32(170, 170, 170), "underline software cursor drawn at (4,4)"

IF tinyGfx < _INVALID_IMAGE THEN _FREEIMAGE tinyGfx

' SCREEN 0 rendering with caller _CONTROLCHR ON preserved
DIM s0 AS LONG: s0 = _NEWIMAGE(80, 25, 0)
_DEST s0: _SOURCE s0
_CONTROLCHR ON
DIM s0Emu AS ANSIPrint
ANSIPrint_Create s0Emu, 80, 25
ANSIPrint_SetMusicEnabled s0Emu, _FALSE
ANSIPrint_SetIceColors s0Emu, _TRUE
ok = ANSIPrint_Write(s0Emu, _CHR_ESC + "[93;44m" + CHR$(0) + CHR$(11) + CHR$(29) + "A")
ANSIPrint_Render s0Emu, s0, 1, 1
TEST_CHECK _CONTROLCHR = 0, "SCREEN 0 render restores caller _CONTROLCHR ON"
TEST_CHECK SCREEN(1, 1) = 0 _ANDALSO SCREEN(1, 2) = 11 _ANDALSO SCREEN(1, 3) = 29 _ANDALSO SCREEN(1, 4) = 65, "SCREEN 0 preserves CP437 bytes 0..31"
TEST_CHECK SCREEN(1, 4, 1) = 30, "SCREEN 0 maps ANSI 93/44 to VGA attr 30"
IF s0 < _INVALID_IMAGE THEN _FREEIMAGE s0
TEST_CASE_END

'-----------------------------------------------------------------------------------------------------------------------
' Timing accumulator helper tests
'-----------------------------------------------------------------------------------------------------------------------
TEST_CASE_BEGIN "Raw-byte-rate timing accumulator"
DIM budget AS DOUBLE: budget = 0#
TEST_CHECK __Test_CalcBytes(16, 240, budget) = 3, "16 ms @ 240 B/s feeds 3 bytes"
TEST_CHECK __Test_CalcBytes(16, 240, budget) = 4, "fractional carry feeds 4 bytes next frame"
budget = 0#
TEST_CHECK __Test_CalcBytes(5000, 1000, budget) = 100, "elapsed time clamped to 100 ms"
budget = 0#
TEST_CHECK __Test_CalcBytes(16, 0, budget) = _LONG_MAX, "0 CPS means unlimited"
TEST_CASE_END

'-----------------------------------------------------------------------------------------------------------------------
' Real demo files regression test (silent)
'-----------------------------------------------------------------------------------------------------------------------
TEST_CASE_BEGIN "Real demo files parse and render without error"
DIM demoNames(1 TO 15) AS STRING
demoNames(1) = "STARACID.MUS.ANS"
demoNames(2) = "BCACID7.ANS"
demoNames(3) = "DEATHLES.ANS"
demoNames(4) = "SIERRA1.ANS"
demoNames(5) = "mfs-pingstruik.ans"
demoNames(6) = "ndh-Cat.ans"
demoNames(7) = "JD-DSOC2.ANS"
demoNames(8) = "aa-fldontcare.ans"
demoNames(9) = "LD-DRON2.ANS"
demoNames(10) = "RO-USTA3.ANS"
demoNames(11) = "RO-USTA4.ANS"
demoNames(12) = "SAVAGE2.ANS"
demoNames(13) = "DOOM.ANS"
demoNames(14) = "TSCACID1.ANS"
demoNames(15) = "RHCP2.ANS"

DIM dIdx AS LONG
FOR dIdx = 1 TO 15
    DIM demoPath AS STRING: demoPath = "../demos/" + demoNames(dIdx)
    TEST_CHECK _FILEEXISTS(demoPath), "demo exists: " + demoNames(dIdx)
    IF _FILEEXISTS(demoPath) THEN
        DIM demoBuf AS STRING: demoBuf = _READFILE$(demoPath)
        DIM dCols AS LONG: dCols = 80
        DIM dRows AS LONG: dRows = 25
        DIM dSauce AS SAUCE
        IF SAUCE_Read(demoBuf, dSauce) THEN
            dCols = ANSIPrint_GetSauceWidth(dSauce)
            dRows = ANSIPrint_GetSauceHeight(dSauce)
        END IF
        DIM demoEmu AS ANSIPrint
        ANSIPrint_Create demoEmu, dCols, dRows
        ANSIPrint_SetMusicEnabled demoEmu, _FALSE
        DIM dummyRes AS _BYTE: dummyRes = ANSIPrint_Write(demoEmu, demoBuf)
        ANSIPrint_Render demoEmu, canvasImg, 1, 1
        TEST_CHECK _TRUE, "parsed and rendered " + demoNames(dIdx)
    END IF
NEXT dIdx
TEST_CASE_END

_DEST _CONSOLE
_SOURCE _CONSOLE
IF canvasImg < _INVALID_IMAGE THEN _FREEIMAGE canvasImg

TEST_END_ALL
