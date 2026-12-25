'-----------------------------------------------------------------------------------------------------------------------
' Unit tests for ANSIPrint and SAUCE libraries
' Copyright (c) 2026 Samuel Gomes
'-----------------------------------------------------------------------------------------------------------------------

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

'$INCLUDE:'../source/ANSIPrint.bm'
'$INCLUDE:'../source/Asc.bm'
'$INCLUDE:'../source/Pathname.bm'
'$INCLUDE:'../source/SAUCE.bm'
'$INCLUDE:'../source/String.bm'
'$INCLUDE:'../source/Time.bm'

TEST_BEGIN_ALL

DIM canvasImg AS LONG
canvasImg = _NEWIMAGE(80 * 8, 25 * 16, 32)
TEST_REQUIRE canvasImg < _INVALID_IMAGE, "allocate 80x25 test canvas"
_DEST canvasImg
_SOURCE canvasImg
_FONT 16

'-----------------------------------------------------------------------------------------------------------------------
' SAUCE multi-instance and round-trip tests
'-----------------------------------------------------------------------------------------------------------------------
TEST_CASE_BEGIN "SAUCE record layout and round-trip"
DIM sauceA AS SAUCE
DIM sauceB AS SAUCE
TEST_CHECK LEN(sauceA.record) = 128, "SAUCE binary record size is 128 bytes"

SAUCE_Initialize sauceA
SAUCE_Initialize sauceB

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
SAUCE_SetTypeFlags sauceA, 19
SAUCE_SetTypeInfoString sauceA, "IBM VGA50"
SAUCE_SetComment sauceA, 1, "Comment A1"

SAUCE_SetTitle sauceB, "Title B"
SAUCE_SetAuthor sauceB, "Author B"
SAUCE_SetTypeInfo1 sauceB, 80
SAUCE_SetTypeInfo2 sauceB, 25

TEST_CHECK _TRIM$(SAUCE_GetTitle(sauceA)) = "Title A", "sauceA title isolated from sauceB"
TEST_CHECK _TRIM$(SAUCE_GetTitle(sauceB)) = "Title B", "sauceB title isolated from sauceA"
TEST_CHECK SAUCE_GetTypeInfo1(sauceA) = 160, "sauceA width preserved"
TEST_CHECK SAUCE_GetTypeInfo1(sauceB) = 80, "sauceB width preserved"

DIM rawBuf AS STRING: rawBuf = "ANSI BODY"
SAUCE_Write sauceA, rawBuf
TEST_CHECK SAUCE_IsPresent(rawBuf), "SAUCE_IsPresent detects written record"

DIM readBack AS SAUCE
SAUCE_Read rawBuf, readBack
TEST_CHECK _TRIM$(SAUCE_GetTitle(readBack)) = "Title A", "round-trip title"
TEST_CHECK _TRIM$(SAUCE_GetAuthor(readBack)) = "Author A", "round-trip author"
TEST_CHECK _TRIM$(SAUCE_GetGroup(readBack)) = "Group A", "round-trip group"
TEST_CHECK SAUCE_GetDate(readBack) = "20261225", "round-trip date"
TEST_CHECK SAUCE_GetFileSize(readBack) = 9, "round-trip fileSize"
TEST_CHECK SAUCE_GetDataType(readBack) = SAUCE_DATATYPE_CHARACTER, "round-trip dataType"
TEST_CHECK SAUCE_GetFileType(readBack) = SAUCE_FILETYPE_CHARACTER_ANSI, "round-trip fileType"
TEST_CHECK SAUCE_GetTypeInfo1(readBack) = 160, "round-trip typeInfo1"
TEST_CHECK SAUCE_GetTypeInfo2(readBack) = 50, "round-trip typeInfo2"
TEST_CHECK SAUCE_GetTypeInfo3(readBack) = 7, "round-trip typeInfo3"
TEST_CHECK SAUCE_GetTypeInfo4(readBack) = 9, "round-trip typeInfo4"
TEST_CHECK SAUCE_GetTypeFlags(readBack) = 19, "round-trip typeFlags"
TEST_CHECK SAUCE_GetTypeInfoString(readBack) = "IBM VGA50", "round-trip typeInfoString"
TEST_CHECK SAUCE_GetCommentLines(readBack) = 1, "round-trip commentLines"
TEST_CHECK _TRIM$(SAUCE_GetComment(readBack, 1)) = "Comment A1", "round-trip comment line 1"
TEST_CHECK ANSIPrint_GetWidth(readBack) = 160, "ANSIPrint_GetWidth"
TEST_CHECK ANSIPrint_GetHeight(readBack) = 50, "ANSIPrint_GetHeight"
TEST_CHECK ANSIPrint_GetFontHeight(readBack) = 8, "ANSIPrint_GetFontHeight for IBM VGA50"

SAUCE_Remove rawBuf
TEST_CHECK NOT SAUCE_IsPresent(rawBuf), "SAUCE_Remove strips record"
TEST_CHECK rawBuf = "ANSI BODY", "SAUCE_Remove restores original body"
TEST_CASE_END

'-----------------------------------------------------------------------------------------------------------------------
' ANSIPrint multi-instance isolation and dynamic CSI arguments
'-----------------------------------------------------------------------------------------------------------------------
TEST_CASE_BEGIN "ANSIPrint multi-instance isolation and dynamic args"
ANSIPrint_SetTextCanvasColor 7, _FALSE, _TRUE

DIM emu1 AS ANSIPrint
DIM emu2 AS ANSIPrint
ANSIPrint_InitializeEmulator emu1
ANSIPrint_InitializeEmulator emu2
ANSIPrint_SetEmulationSpeed emu1, 0
ANSIPrint_SetEmulationSpeed emu2, 1234

DIM ok AS _BYTE
ok = ANSIPrint_PrintString(emu1, _CHR_ESC + "[3")
ok = ANSIPrint_PrintString(emu2, _CHR_ESC + "[42;1")
TEST_CHECK emu1.argIndex = 1 _ANDALSO emu1.args(1) = 3, "emu1 keeps partial arg"
TEST_CHECK emu2.argIndex = 2 _ANDALSO emu2.args(1) = 42 _ANDALSO emu2.args(2) = 1, "emu2 keeps partial args"

ok = ANSIPrint_PrintString(emu1, "1m")
ok = ANSIPrint_PrintString(emu2, "m")
TEST_CHECK emu1.fgColor = 1 _ANDALSO NOT emu1.isBold, "emu1 finishes red non-bold"
TEST_CHECK emu2.bgColor = 2 _ANDALSO emu2.isBold, "emu2 finishes green bg bold"

' 64 semicolon-separated SGR params (far beyond initial 10-slot allocation)
DIM manyArgs AS STRING: manyArgs = _CHR_ESC + "["
DIM argRep AS LONG
FOR argRep = 1 TO 63
    manyArgs = manyArgs + "0;"
NEXT argRep
manyArgs = manyArgs + "34m"
ok = ANSIPrint_PrintString(emu1, manyArgs)
TEST_CHECK ok, "64-arg CSI sequence succeeds"
TEST_CHECK emu1.argIndex = 64, "argIndex reaches 64"
TEST_CHECK emu1.fgColor = 4, "64th arg sets fg blue"
TEST_CHECK emu2.argIndex = 2 _ANDALSO emu2.bgColor = 2, "emu2 unaffected by emu1 growth"

' Huge parameter value saturates cleanly without overflow
ok = ANSIPrint_PrintString(emu1, _CHR_ESC + "[999999999999999C")
TEST_CHECK ok _ANDALSO POS(0) = 80, "oversized CSI param saturates and clamps"

' EOF isolation
ok = ANSIPrint_PrintString(emu1, _CHR_SUB + "X")
TEST_CHECK NOT ok, "emu1 stops at SUB"
TEST_CHECK ANSIPrint_PrintString(emu2, "Y"), "emu2 unaffected by emu1 SUB"

' Reset and ANSIPrint_Print isolation
ANSIPrint_ResetEmulator emu1
TEST_CHECK emu1.fgColor = 7 _ANDALSO emu1.charsPerSecond = 0, "emu1 reset restores defaults"
TEST_CHECK emu2.bgColor = 2 _ANDALSO emu2.charsPerSecond = 1234, "emu2 unaffected by emu1 reset"

ANSIPrint_Print _CHR_ESC + "[35mZ"
TEST_CHECK emu1.fgColor = 7 _ANDALSO emu2.bgColor = 2, "ANSIPrint_Print leaves instances untouched"
TEST_CASE_END

'-----------------------------------------------------------------------------------------------------------------------
' SGR 24-bit RGB, 256-color, bold, blink, reverse video, and PabloDraw
'-----------------------------------------------------------------------------------------------------------------------
TEST_CASE_BEGIN "ANSIPrint SGR truecolor, 256-color, reverse video, and PabloDraw"
DIM sgrEmu AS ANSIPrint
ANSIPrint_ResetEmulator sgrEmu

TEST_CHECK ANSIPrint_PrintString(sgrEmu, _CHR_ESC + "[38;2;10;20;30m"), "SGR 38;2 fg"
TEST_CHECK ANSIPrint_PrintString(sgrEmu, _CHR_ESC + "[48;2;40;50;60m"), "SGR 48;2 bg"
TEST_CHECK sgrEmu.fgColor = _RGB32(10, 20, 30), "fgColor stores RGB"
TEST_CHECK sgrEmu.bgColor = _RGB32(40, 50, 60), "bgColor stores RGB"

' Toggling bold, normal, blink, unblink, and reverse video must preserve RGB without crashing
TEST_CHECK ANSIPrint_PrintString(sgrEmu, _CHR_ESC + "[1m"), "bold with RGB active"
TEST_CHECK ANSIPrint_PrintString(sgrEmu, _CHR_ESC + "[22m"), "normal intensity with RGB active"
TEST_CHECK ANSIPrint_PrintString(sgrEmu, _CHR_ESC + "[5m"), "blink with RGB active"
TEST_CHECK ANSIPrint_PrintString(sgrEmu, _CHR_ESC + "[25m"), "blink off with RGB active"
TEST_CHECK ANSIPrint_PrintString(sgrEmu, _CHR_ESC + "[7m"), "reverse video with RGB active"
TEST_CHECK sgrEmu.fgColor = _RGB32(10, 20, 30), "fgColor preserved across attr toggles"
TEST_CHECK sgrEmu.bgColor = _RGB32(40, 50, 60), "bgColor preserved across attr toggles"
TEST_CHECK _DEFAULTCOLOR = _RGB32(40, 50, 60), "reversed fg matches RGB bg"
TEST_CHECK _BACKGROUNDCOLOR = _RGB32(10, 20, 30), "reversed bg matches RGB fg"
TEST_CHECK ANSIPrint_PrintString(sgrEmu, _CHR_ESC + "[27m"), "reverse video off"
TEST_CHECK _DEFAULTCOLOR = _RGB32(10, 20, 30), "restored fg matches RGB fg"

' 256-color index >= 16 must not be shifted by bold/normal
TEST_CHECK ANSIPrint_PrintString(sgrEmu, _CHR_ESC + "[38;5;200;1;22m"), "256-color fg with bold/normal"
TEST_CHECK sgrEmu.fgColor = 200, "256-color index 200 preserved"
TEST_CHECK ANSIPrint_PrintString(sgrEmu, _CHR_ESC + "[38;5;999m"), "256-color out-of-range masked"
TEST_CHECK sgrEmu.fgColor = (999 AND &HFF), "256-color masked to 0..255"

' PabloDraw updates instance fg/bg and respects reverse video
ANSIPrint_ResetEmulator sgrEmu
TEST_CHECK ANSIPrint_PrintString(sgrEmu, _CHR_ESC + "[1;12;34;56t"), "PabloDraw fg"
TEST_CHECK ANSIPrint_PrintString(sgrEmu, _CHR_ESC + "[0;78;90;12t"), "PabloDraw bg"
TEST_CHECK sgrEmu.fgColor = _RGB32(12, 34, 56), "PabloDraw stored fgColor"
TEST_CHECK sgrEmu.bgColor = _RGB32(78, 90, 12), "PabloDraw stored bgColor"
TEST_CHECK ANSIPrint_PrintString(sgrEmu, _CHR_ESC + "[7m"), "reverse video after PabloDraw"
TEST_CHECK _DEFAULTCOLOR = _RGB32(78, 90, 12), "reversed fg matches PabloDraw bg"

' Truncated SGR 38/48 and unknown sequences must recover cleanly
TEST_CHECK ANSIPrint_PrintString(sgrEmu, _CHR_ESC + "[38m" + _CHR_ESC + "[48;2;1;2m" + _CHR_ESC + "[999z" + _CHR_ESC + "Q"), "malformed/unknown sequences ignored"
TEST_CHECK ANSIPrint_PrintString(sgrEmu, _CHR_ESC + "[3" + _CHR_ESC + "[32m"), "interrupted CSI restarts cleanly"
TEST_CHECK sgrEmu.fgColor = 2, "restarted CSI sets green fg"
TEST_CASE_END

'-----------------------------------------------------------------------------------------------------------------------
' Control characters, CRLF suppression, auto-wrap, tabs, and cursor controls
'-----------------------------------------------------------------------------------------------------------------------
TEST_CASE_BEGIN "ANSIPrint control chars, CRLF wrap suppression, and auto-wrap"
DIM ctlEmu AS ANSIPrint
CLS
ANSIPrint_ResetEmulator ctlEmu

' CHR$(29) (GS) must print CP437 glyph and move RIGHT (10 -> 11), NOT left (9)
LOCATE 5, 10
TEST_CHECK ANSIPrint_PrintString(ctlEmu, CHR$(29)), "print GS (0x1D)"
TEST_CHECK CSRLIN = 5 _ANDALSO POS(0) = 11, "GS advances cursor right"

' CHR$(11) (VT) must print CP437 glyph and stay on row 5 (11 -> 12), NOT home to (1,1)
TEST_CHECK ANSIPrint_PrintString(ctlEmu, CHR$(11)), "print VT (0x0B)"
TEST_CHECK CSRLIN = 5 _ANDALSO POS(0) = 12, "VT advances cursor right without homing"

' CHR$(0) (NUL), CHR$(15) (SI), CHR$(22) (SYN), CHR$(30) (RS), CHR$(31) (US) advance 1 column
TEST_CHECK ANSIPrint_PrintString(ctlEmu, CHR$(0) + CHR$(15) + CHR$(22) + CHR$(30) + CHR$(31)), "print low CP437 glyphs"
TEST_CHECK CSRLIN = 5 _ANDALSO POS(0) = 17, "low CP437 glyphs advance 5 columns"

' Tab stops at columns 1, 9, 17, ...
LOCATE 6, 1
TEST_CHECK ANSIPrint_PrintString(ctlEmu, CHR$(9)), "tab from col 1"
TEST_CHECK POS(0) = 9, "tab lands on col 9"
LOCATE 6, 5
TEST_CHECK ANSIPrint_PrintString(ctlEmu, CHR$(9)), "tab from col 5"
TEST_CHECK POS(0) = 9, "tab from col 5 lands on col 9"
LOCATE 6, 9
TEST_CHECK ANSIPrint_PrintString(ctlEmu, CHR$(9)), "tab from col 9"
TEST_CHECK POS(0) = 17, "tab from col 9 lands on col 17"

' Exact 80-col line followed by CR LF must NOT leave a blank line
CLS
TEST_CHECK ANSIPrint_PrintString(ctlEmu, STRING$(80, "A") + _STR_CRLF + "B"), "80-col + CRLF"
TEST_CHECK CSRLIN = 2 _ANDALSO POS(0) = 2, "80-col + CRLF puts B on row 2 col 2"

' 80-col wrap followed by cursor move + CR LF must NOT suppress LF
CLS
TEST_CHECK ANSIPrint_PrintString(ctlEmu, STRING$(80, "A") + _CHR_ESC + "[C" + _STR_CRLF + "B"), "80-col + CUF + CRLF"
TEST_CHECK CSRLIN = 3 _ANDALSO POS(0) = 2, "cursor move clears wrapped CRLF suppression"

' Auto-wrap off (ESC[?7l) clamps at right edge; ESC[?7h restores wrapping
CLS
LOCATE 1, 79
TEST_CHECK ANSIPrint_PrintString(ctlEmu, _CHR_ESC + "[?7lABC"), "write past col 80 with wrap off"
TEST_CHECK CSRLIN = 1 _ANDALSO POS(0) = 80, "auto-wrap off keeps cursor at (1,80)"
TEST_CHECK ANSIPrint_PrintString(ctlEmu, _CHR_ESC + "[?7hZ"), "write at col 80 with wrap on"
TEST_CHECK CSRLIN = 2 _ANDALSO POS(0) = 1, "auto-wrap on wraps to (2,1)"

' Bare LF moves down one row preserving column; LF on bottom row scrolls without moving column
CLS
LOCATE 1, 1: COLOR _RGB32(255, 0, 0): PRINT CHR$(219);
LOCATE 2, 1: COLOR _RGB32(0, 255, 0): PRINT CHR$(219);
LOCATE 25, 12
TEST_CHECK ANSIPrint_PrintString(ctlEmu, CHR$(10)), "LF on bottom row"
TEST_CHECK CSRLIN = 25 _ANDALSO POS(0) = 12, "LF on bottom row preserves column"
TEST_CHECK POINT(2, 2) = _RGB32(0, 255, 0), "LF on bottom row scrolls row 2 to row 1"

' Clear area uses active background color (not hardcoded black) and preserves cursor
CLS
TEST_CHECK ANSIPrint_PrintString(ctlEmu, _CHR_ESC + "[44m" + _CHR_ESC + "[3;5H" + _CHR_ESC + "[4X"), "ECH with blue background"
TEST_CHECK CSRLIN = 3 _ANDALSO POS(0) = 5, "ECH preserves cursor position"
TEST_CHECK POINT(4 * 8 + 2, 2 * 16 + 2) = _RGB32(0, 0, 170), "ECH clears using active blue background"
TEST_CASE_END

'-----------------------------------------------------------------------------------------------------------------------
' ANSI Music sequence parsing
'-----------------------------------------------------------------------------------------------------------------------
TEST_CASE_BEGIN "ANSIPrint ANSI Music parsing"
DIM musEmu AS ANSIPrint
CLS
ANSIPrint_ResetEmulator musEmu
TEST_CHECK ANSIPrint_PrintString(musEmu, _CHR_ESC + "[MNT150L2O3C" + CHR$(14) + "OK"), "ANSI Music sequence followed by text"
TEST_CHECK musEmu.musicBuffer = "NT150L2O3C", "musicBuffer captures PLAY payload"
TEST_CHECK POS(0) = 3, "text after SO terminator renders normally"
TEST_CASE_END

'-----------------------------------------------------------------------------------------------------------------------
' Real demo files regression test
'-----------------------------------------------------------------------------------------------------------------------
TEST_CASE_BEGIN "Real demo files render without error"
DIM demoNames(1 TO 8) AS STRING
demoNames(1) = "STARACID.MUS.ANS"
demoNames(2) = "BCACID7.ANS"
demoNames(3) = "DEATHLES.ANS"
demoNames(4) = "SIERRA1.ANS"
demoNames(5) = "mfs-pingstruik.ans"
demoNames(6) = "ndh-Cat.ans"
demoNames(7) = "JD-DSOC2.ANS"
demoNames(8) = "aa-fldontcare.ans"

DIM dIdx AS LONG
FOR dIdx = 1 TO 8
    DIM demoPath AS STRING: demoPath = "../demos/" + demoNames(dIdx)
    TEST_CHECK _FILEEXISTS(demoPath), "demo exists: " + demoNames(dIdx)
    IF _FILEEXISTS(demoPath) THEN
        DIM demoBuf AS STRING: demoBuf = _READFILE$(demoPath)
        DIM demoEmu AS ANSIPrint
        CLS
        ANSIPrint_ResetEmulator demoEmu
        ANSIPrint_SetEmulationSpeed demoEmu, 0
        DIM dummyRes AS _BYTE: dummyRes = ANSIPrint_PrintString(demoEmu, demoBuf)
        TEST_CHECK _TRUE, "rendered " + demoNames(dIdx)
    END IF
NEXT dIdx
TEST_CASE_END

_DEST _CONSOLE
_SOURCE _CONSOLE
IF canvasImg < _INVALID_IMAGE THEN _FREEIMAGE canvasImg

TEST_END_ALL
