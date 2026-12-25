# API Documentation

ANSI Print 64 provides two reusable pure QB64-PE libraries in `source/`:

- [`source/ANSIPrint.bi`](../source/ANSIPrint.bi) / [`source/ANSIPrint.bm`](../source/ANSIPrint.bm) — Headless backing cell grid ANSI/ANSImation emulator with decoupled `_PRINTSTRING` rendering (`SCREEN 0` and 4/8/32bpp graphics modes)
- [`source/SAUCE.bi`](../source/SAUCE.bi) / [`source/SAUCE.bm`](../source/SAUCE.bm) — Multi-instance SAUCE metadata reader/writer

## Integration

Copy the required `.bi` and `.bm` files from `source/` into your project:

- `ANSIPrint.bi` / `ANSIPrint.bm` depend on `Asc.bi`, `SAUCE.bi`, and `Time.bi`.
- `SAUCE.bi` / `SAUCE.bm` depend on `Asc.bi` and `String.bi`.
- Include the `.bi` headers before declarations/types that reference them, and include the `.bm` implementation files (`ANSIPrint.bm`, `Asc.bm`, `SAUCE.bm`, `String.bm`, `Time.bm`) in alphabetical order in your main `.bas` file before program logic. See [`source/ANSIPrint64.bas`](../source/ANSIPrint64.bas).
- `ANSIPrint` owns **zero** QB64-PE image handles. Multiple independent instances can coexist freely, and no `Free` call is required.
- `_CONTROLCHR` is left untouched in graphics modes; in `SCREEN 0` (`_PIXELSIZE = 0`), `ANSIPrint_Render` temporarily disables `_CONTROLCHR` solely to draw CP437 glyphs `0..31` accurately and restores the caller's exact `_CONTROLCHR` setting before returning.

---

## ANSIPrint API (`source/ANSIPrint.bi`)

### Constants

```qb64
' Cell attribute bit flags (ANSIPrint_Cell.attrs)
CONST ANSIPRINT_ATTR_NONE~%%      = 0~%%
CONST ANSIPRINT_ATTR_BOLD~%%      = 1~%%
CONST ANSIPRINT_ATTR_DIM~%%       = 2~%%
CONST ANSIPRINT_ATTR_ITALIC~%%    = 4~%%   ' Tracked; glyph shearing deferred
CONST ANSIPRINT_ATTR_UNDERLINE~%% = 8~%%
CONST ANSIPRINT_ATTR_BLINK~%%     = 16~%%
CONST ANSIPRINT_ATTR_INVERT~%%    = 32~%%
CONST ANSIPRINT_ATTR_CONCEAL~%%   = 64~%%
CONST ANSIPRINT_ATTR_STRIKE~%%    = 128~%%

' Cell color encoding modes (ANSIPrint_Cell.fgMode / bgMode)
CONST ANSIPRINT_COLOR_LEGACY16~%%   = 0~%%
CONST ANSIPRINT_COLOR_PALETTE256~%% = 1~%%
CONST ANSIPRINT_COLOR_RGB~%%        = 2~%%

' Cursor shapes (DECSCUSR)
CONST ANSIPRINT_CURSOR_DEFAULT~%%   = 0~%%
CONST ANSIPRINT_CURSOR_BLOCK~%%     = 1~%%
CONST ANSIPRINT_CURSOR_UNDERLINE~%% = 2~%%
CONST ANSIPRINT_CURSOR_BAR~%%       = 3~%%

' Line-wrap modes
CONST ANSIPRINT_WRAP_AUTO~%%        = 0~%% ' DOS/ANSI.SYS-compatible relative moves + CRLF suppression
CONST ANSIPRINT_WRAP_VT100~%%       = 1~%% ' Strict VT100/xterm deferred wrap
```

### Types

- `ANSIPrint_Cell` — 12-byte POD backing grid cell:
  - `ch AS _UNSIGNED _BYTE` (CP437 byte)
  - `fgMode AS _UNSIGNED _BYTE`, `bgMode AS _UNSIGNED _BYTE` (`ANSIPRINT_COLOR_*`)
  - `attrs AS _UNSIGNED _BYTE` (bitmask of `ANSIPRINT_ATTR_*`)
  - `fgColor AS _UNSIGNED LONG`, `bgColor AS _UNSIGNED LONG` (palette index or `_RGB32`)
- `ANSIPrint` — Per-instance headless emulator state (cell grid, dirty rows, dynamic scrollback, alternate screen buffer, tab stops, cursor/scroll region, SGR rendition, blink phase, saved states, side channels, and parser state).

### Procedures

```qb64
' Lifecycle and configuration
DECLARE SUB ANSIPrint_Create (emu AS ANSIPrint, cols AS LONG, rows AS LONG)
DECLARE SUB ANSIPrint_Reset (emu AS ANSIPrint)
DECLARE SUB ANSIPrint_Resize (emu AS ANSIPrint, cols AS LONG, rows AS LONG)
DECLARE SUB ANSIPrint_Clear (emu AS ANSIPrint)
DECLARE SUB ANSIPrint_SetIceColors (emu AS ANSIPrint, enabled AS _BYTE)
DECLARE SUB ANSIPrint_SetMusicEnabled (emu AS ANSIPrint, enabled AS _BYTE)
DECLARE SUB ANSIPrint_SetCursorVisible (emu AS ANSIPrint, isVisible AS _BYTE)
DECLARE SUB ANSIPrint_SetCursorBlink (emu AS ANSIPrint, enabled AS _BYTE)
DECLARE SUB ANSIPrint_SetAutoWrap (emu AS ANSIPrint, enabled AS _BYTE)
DECLARE SUB ANSIPrint_SetWrapMode (emu AS ANSIPrint, mode AS _UNSIGNED _BYTE)
DECLARE SUB ANSIPrint_SetCursorShape (emu AS ANSIPrint, shape AS _UNSIGNED _BYTE)
DECLARE SUB ANSIPrint_SetScrollEnabled (emu AS ANSIPrint, enabled AS _BYTE)
DECLARE SUB ANSIPrint_SetScrollbackLimit (emu AS ANSIPrint, maxRows AS LONG)

' Non-blocking input feeding
DECLARE FUNCTION ANSIPrint_WriteByte (emu AS ANSIPrint, ch AS _UNSIGNED _BYTE) AS _BYTE
DECLARE FUNCTION ANSIPrint_Write (emu AS ANSIPrint, text AS STRING) AS _BYTE

' Rendering and timing
DECLARE SUB ANSIPrint_UpdateBlink (emu AS ANSIPrint)
DECLARE SUB ANSIPrint_Render (emu AS ANSIPrint, targetImage AS LONG, viewLeftCol AS LONG, viewTopRow AS LONG)
DECLARE SUB ANSIPrint_Invalidate (emu AS ANSIPrint)
DECLARE SUB ANSIPrint_Print (ansiText AS STRING)

' State, cell, and side-channel inspection
DECLARE FUNCTION ANSIPrint_GetWidth (emu AS ANSIPrint) AS LONG
DECLARE FUNCTION ANSIPrint_GetHeight (emu AS ANSIPrint) AS LONG
DECLARE FUNCTION ANSIPrint_GetCursorColumn (emu AS ANSIPrint) AS LONG
DECLARE FUNCTION ANSIPrint_GetCursorRow (emu AS ANSIPrint) AS LONG
DECLARE FUNCTION ANSIPrint_GetScrollbackCount (emu AS ANSIPrint) AS LONG
DECLARE SUB ANSIPrint_GetCell (emu AS ANSIPrint, col AS LONG, row AS LONG, cellOut AS ANSIPrint_Cell)
DECLARE SUB ANSIPrint_GetScrollbackCell (emu AS ANSIPrint, scrollRow AS LONG, col AS LONG, cellOut AS ANSIPrint_Cell)
DECLARE FUNCTION ANSIPrint_GetRowText (emu AS ANSIPrint, row AS LONG) AS STRING
DECLARE FUNCTION ANSIPrint_GetWindowTitle (emu AS ANSIPrint) AS STRING
DECLARE FUNCTION ANSIPrint_GetMusicBuffer (emu AS ANSIPrint) AS STRING
DECLARE FUNCTION ANSIPrint_GetResponse (emu AS ANSIPrint) AS STRING
DECLARE FUNCTION ANSIPrint_IsDirty (emu AS ANSIPrint) AS _BYTE
DECLARE FUNCTION ANSIPrint_IsMusicEnabled (emu AS ANSIPrint) AS _BYTE
DECLARE FUNCTION ANSIPrint_IsIceColors (emu AS ANSIPrint) AS _BYTE

' SAUCE canvas metadata helpers
DECLARE FUNCTION ANSIPrint_GetSauceWidth (sauceData AS SAUCE) AS LONG
DECLARE FUNCTION ANSIPrint_GetSauceHeight (sauceData AS SAUCE) AS LONG
DECLARE FUNCTION ANSIPrint_GetSauceFontHeight (sauceData AS SAUCE) AS _UNSIGNED _BYTE
DECLARE FUNCTION ANSIPrint_GetSauceIceColors (sauceData AS SAUCE) AS _BYTE
```

### Supported Emulation Highlights

- **Wrap & controls:** VT100/xterm/PabloDraw deferred wrap (`pendingWrap`), `NUL` (CP437 literal), `BEL` (gated on `musicEnabled`), `BS`, `HT` (dynamic tab stops), `LF`, `FF`, `CR`, `SUB` (EOF), `ESC`; all other bytes render literally as CP437 glyphs.
- **Escape sequences:** `ESC 7`/`8` (`DECSC`/`DECSR` full state), `ESC D` (`IND`), `ESC E` (`NEL`), `ESC H` (`HTS`), `ESC M` (`RI`), `ESC c` (`RIS`), `ESC P`/`X`/`^`/`_`/`]` (`DCS`/`SOS`/`PM`/`APC`/`OSC`, with `OSC 0`/`2` updating `windowTitle` via `BEL` or `ST`).
- **CSI sequences:** `CUU`/`CUD`/`CUF`/`CUB`/`CNL`/`CPL`/`CHA`/`HPA`/`HPR`/`VPA`/`VPR`/`CUP`/`HVP`/`SCP`/`RCP`, `CHT`/`CBT`/`TBC`, `ED 0..3` (`ED 3` clears scrollback), `EL 0..2`, `ECH`, `ICH`, `DCH`, `IL`, `DL`, `SU`, `SD`, `DECSTBM`, `DECSCUSR` (`CSI n SP q`), `DECSTR` (`CSI ! p`), `DSR 5`/`6`, `DA` (`CSI c`), `KKR` (`CSI ... p` safely ignored).
- **Colors & attributes:** SGR `0, 1, 2, 3/23, 4/24, 5/6/25, 7/27, 8/28, 9/29, 22, 30..39, 40..49, 90..97, 100..107`, both semicolon (`38;2;r;g;b`, `38;5;n`) and ISO 8613-6 colon (`38:2::r:g:b`, `38:2:r:g:b`, `38:5:n`) forms, plus PabloDraw 24bpp (`CSI 0/1;r;g;b t`).
- **DEC private modes (multi-parameter):** `?7` (`autoWrap`), `?12` (cursor blink), `?25` (cursor visibility), `?33` (iCE colors), `?47` / `?1049` (alternate screen buffer).
- **ANSI Music (`ESC[M...SO`):** Enabled by default (`musicEnabled = _TRUE`). Disambiguated from `DL 1` via next-byte inspection. Payloads are stored raw in `musicBuffer` and sanitized before `PLAY` (strips unknown/unsafe QB64 extensions and dangling dots, clamps numeric arguments, and defaults to background `MB` unless `MF` is explicitly specified).

### Notes

- `ANSIPrint_GetRowText` returns the exact raw `cols`-byte CP437 row string (not right-trimmed).
- `ANSIPrint_GetResponse` returns and drains queued terminal replies (`DSR`, `CPR`, `DA`).
- `ANSIPrint_Render` restores the caller's `_DEST`, `COLOR`, `_PRINTMODE` (graphics), and `_CONTROLCHR` (`SCREEN 0`).

---

## SAUCE API (`source/SAUCE.bi`)

Primary type: `SAUCE` (contains fixed 128-byte `record AS __SAUCE_Record` and `comments AS STRING`). The library has no global mutable state, so multiple independent `SAUCE` instances can be used concurrently.

```qb64
' Record detection, initialization, and I/O
DECLARE FUNCTION SAUCE_IsPresent (buffer AS STRING) AS _BYTE
DECLARE SUB SAUCE_Remove (buffer AS STRING)
DECLARE SUB SAUCE_Initialize (sauceData AS SAUCE)
DECLARE FUNCTION SAUCE_Read (buffer AS STRING, sauceData AS SAUCE) AS _BYTE
DECLARE SUB SAUCE_Write (sauceData AS SAUCE, buffer AS STRING)

' Metadata getters and setters
DECLARE FUNCTION SAUCE_GetVersion (sauceData AS SAUCE) AS STRING
DECLARE FUNCTION SAUCE_GetTitle (sauceData AS SAUCE) AS STRING
DECLARE SUB SAUCE_SetTitle (sauceData AS SAUCE, caption AS STRING)
DECLARE FUNCTION SAUCE_GetAuthor (sauceData AS SAUCE) AS STRING
DECLARE SUB SAUCE_SetAuthor (sauceData AS SAUCE, author AS STRING)
DECLARE FUNCTION SAUCE_GetGroup (sauceData AS SAUCE) AS STRING
DECLARE SUB SAUCE_SetGroup (sauceData AS SAUCE, groupName AS STRING)
DECLARE FUNCTION SAUCE_GetDate (sauceData AS SAUCE) AS STRING
DECLARE SUB SAUCE_SetDate (sauceData AS SAUCE, dateText AS STRING)
DECLARE FUNCTION SAUCE_GetFileSize (sauceData AS SAUCE) AS _UNSIGNED LONG
DECLARE FUNCTION SAUCE_GetDataType (sauceData AS SAUCE) AS _UNSIGNED _BYTE
DECLARE SUB SAUCE_SetDataType (sauceData AS SAUCE, dataType AS _UNSIGNED _BYTE)
DECLARE FUNCTION SAUCE_GetFileType (sauceData AS SAUCE) AS _UNSIGNED _BYTE
DECLARE SUB SAUCE_SetFileType (sauceData AS SAUCE, fileType AS _UNSIGNED _BYTE)
DECLARE FUNCTION SAUCE_GetTypeInfo1 (sauceData AS SAUCE) AS _UNSIGNED INTEGER ' 2, 3, 4 also available
DECLARE SUB SAUCE_SetTypeInfo1 (sauceData AS SAUCE, typeInfo AS _UNSIGNED INTEGER) ' 2, 3, 4 also available
DECLARE FUNCTION SAUCE_GetCommentLines (sauceData AS SAUCE) AS _UNSIGNED _BYTE
DECLARE FUNCTION SAUCE_GetTypeFlags (sauceData AS SAUCE) AS _UNSIGNED _BYTE
DECLARE SUB SAUCE_SetTypeFlags (sauceData AS SAUCE, typeFlags AS _UNSIGNED _BYTE)
DECLARE FUNCTION SAUCE_GetTypeInfoString (sauceData AS SAUCE) AS STRING
DECLARE SUB SAUCE_SetTypeInfoString (sauceData AS SAUCE, typeInfo AS STRING)
DECLARE FUNCTION SAUCE_GetComment (sauceData AS SAUCE, commentLine AS _UNSIGNED _BYTE) AS STRING
DECLARE SUB SAUCE_SetComment (sauceData AS SAUCE, commentLine AS _UNSIGNED _BYTE, comment AS STRING)
DECLARE SUB SAUCE_ClearComments (sauceData AS SAUCE)
```

- `SAUCE_DATATYPE_*`, `SAUCE_FILETYPE_*`, and `SAUCE_ANSIFLAG_*` (`NONBLINK`, `LS_MASK`, `LS_LEGACY`, `LS_8PX`, `LS_9PX`, `AR_MASK`, `AR_LEGACY`, `AR_STRETCH`, `AR_SQUARE`) constants (`_UNSIGNED _BYTE`) are defined in `source/SAUCE.bi`.
- `SAUCE_Read` returns `_TRUE` when a SAUCE record was found and parsed, or `_FALSE` (after initializing `sauceData` to defaults) when absent.
- `SAUCE_Get*` routines are read-only (returning `""` or `0` on uninitialized records) and right-trim trailing spaces / embedded NUL suffixes from `Title`, `Author`, `Group`, `Comment`, and `TInfoS`.
- `SAUCE_GetComment` returns `""` if `commentLine` is `0` or exceeds `commentLines`.
- `SAUCE_SetTypeInfoString` accepts up to 22 bytes and pads unused trailing bytes with binary zero (`0x00`).
- `SAUCE_Remove` only strips the byte preceding `COMNT`/`SAUCE` when it is an EOF (`SUB` / `0x1A`) byte.
- `SAUCE_Write` writes ASCII version `"00"` when unset, pads any partial comment line to 64 bytes, and keeps `commentLines` strictly synced with the `COMNT` block.

---

## Complete Runnable Examples

### 1. One-Shot Rendering (`ANSIPrint_Print`)

```qb64
_DEFINE A-Z AS LONG
OPTION _EXPLICIT
OPTION BASE 1
'$STATIC

'$INCLUDE:'source/ANSIPrint.bi'
'$INCLUDE:'source/Asc.bi'
'$INCLUDE:'source/SAUCE.bi'
'$INCLUDE:'source/String.bi'
'$INCLUDE:'source/Time.bi'

SCREEN _NEWIMAGE(640, 400, 32)
_FONT 16

ANSIPrint_Print _CHR_ESC + "[1;33;44m Hello ANSI Print 64! " + _CHR_ESC + "[0m" + _STR_CRLF + _
    _CHR_ESC + "[38:2::255:120:40mTruecolor text" + _CHR_ESC + "[0m"

SLEEP
SYSTEM

'$INCLUDE:'source/ANSIPrint.bm'
'$INCLUDE:'source/Asc.bm'
'$INCLUDE:'source/SAUCE.bm'
'$INCLUDE:'source/String.bm'
'$INCLUDE:'source/Time.bm'
```

### 2. Non-Blocking Byte-Rate Streaming & Dirty-Row Render Loop

```qb64
_DEFINE A-Z AS LONG
OPTION _EXPLICIT
OPTION BASE 1
'$STATIC

'$INCLUDE:'source/ANSIPrint.bi'
'$INCLUDE:'source/Asc.bi'
'$INCLUDE:'source/SAUCE.bi'
'$INCLUDE:'source/String.bi'
'$INCLUDE:'source/Time.bi'

DIM canvas AS LONG: canvas = _NEWIMAGE(640, 400, 32)
SCREEN canvas
_FONT 16

DIM streamData AS STRING: streamData = _READFILE$("demos/JD-DSOC2.ANS")
DIM cols AS LONG: cols = 80
DIM rows AS LONG: rows = 25
DIM iceMode AS _BYTE: iceMode = _TRUE
DIM rec AS SAUCE
IF SAUCE_Read(streamData, rec) THEN
    cols = ANSIPrint_GetSauceWidth(rec)
    rows = ANSIPrint_GetSauceHeight(rec)
    iceMode = ANSIPrint_GetSauceIceColors(rec)
END IF

DIM emu AS ANSIPrint
ANSIPrint_Create emu, cols, rows
ANSIPrint_SetIceColors emu, iceMode

DIM cps AS LONG: cps = 1920 ' ~19200 baud (8N1)
DIM bytePos AS LONG: bytePos = 1
DIM budget AS DOUBLE: budget = 0#
DIM lastTick AS _UNSIGNED _INTEGER64: lastTick = Time_GetMilliseconds

DO
    DIM nowTick AS _UNSIGNED _INTEGER64: nowTick = Time_GetMilliseconds
    DIM elapsed AS _UNSIGNED _INTEGER64: elapsed = nowTick - lastTick
    lastTick = nowTick
    IF elapsed > 100 THEN elapsed = 100

    IF bytePos <= LEN(streamData) THEN
        budget = budget + (elapsed * cps) / 1000#
        DIM count AS LONG: count = INT(budget)
        IF count > 0 THEN budget = budget - count
        DIM i AS LONG
        FOR i = 1 TO count
            IF bytePos > LEN(streamData) THEN EXIT FOR
            IF NOT ANSIPrint_WriteByte(emu, ASC(streamData, bytePos)) THEN
                bytePos = LEN(streamData) + 1
                EXIT FOR
            END IF
            bytePos = bytePos + 1
        NEXT i
        lastTick = Time_GetMilliseconds ' Resync after any foreground MF music
    END IF

    ANSIPrint_UpdateBlink emu
    IF ANSIPrint_IsDirty(emu) THEN
        ANSIPrint_Render emu, canvas, 1, 1
    END IF

    _LIMIT 60
LOOP UNTIL _KEYHIT = _KEY_ESC
SYSTEM

'$INCLUDE:'source/ANSIPrint.bm'
'$INCLUDE:'source/Asc.bm'
'$INCLUDE:'source/SAUCE.bm'
'$INCLUDE:'source/String.bm'
'$INCLUDE:'source/Time.bm'
```

### 3. Multiple Independent Instances

```qb64
_DEFINE A-Z AS LONG
OPTION _EXPLICIT
OPTION BASE 1
'$STATIC

'$INCLUDE:'source/ANSIPrint.bi'
'$INCLUDE:'source/Asc.bi'
'$INCLUDE:'source/SAUCE.bi'
'$INCLUDE:'source/String.bi'
'$INCLUDE:'source/Time.bi'

DIM leftPane AS LONG: leftPane = _NEWIMAGE(320, 200, 32)
DIM rightPane AS LONG: rightPane = _NEWIMAGE(320, 200, 32)
DIM winImg AS LONG: winImg = _NEWIMAGE(640, 200, 32)
SCREEN winImg

DIM emuA AS ANSIPrint, emuB AS ANSIPrint
ANSIPrint_Create emuA, 40, 12
ANSIPrint_Create emuB, 40, 12
ANSIPrint_SetMusicEnabled emuB, _FALSE

DIM ok AS _BYTE
ok = ANSIPrint_Write(emuA, _CHR_ESC + "[32mPane A" + _STR_CRLF + "Active instance 1")
ok = ANSIPrint_Write(emuB, _CHR_ESC + "[36mPane B" + _STR_CRLF + "Active instance 2")

_DEST leftPane: _FONT 16
_DEST rightPane: _FONT 16
ANSIPrint_Render emuA, leftPane, 1, 1
ANSIPrint_Render emuB, rightPane, 1, 1

_DEST winImg
_PUTIMAGE (0, 0), leftPane
_PUTIMAGE (320, 0), rightPane

SLEEP
_FREEIMAGE leftPane
_FREEIMAGE rightPane
SYSTEM

'$INCLUDE:'source/ANSIPrint.bm'
'$INCLUDE:'source/Asc.bm'
'$INCLUDE:'source/SAUCE.bm'
'$INCLUDE:'source/String.bm'
'$INCLUDE:'source/Time.bm'
```

### 4. Inspecting Cells, Row Text, Scrollback, Window Title, Music, and Replies

```qb64
_DEFINE A-Z AS LONG
OPTION _EXPLICIT
OPTION BASE 1
'$STATIC

$CONSOLE:ONLY

'$INCLUDE:'source/ANSIPrint.bi'
'$INCLUDE:'source/Asc.bi'
'$INCLUDE:'source/SAUCE.bi'
'$INCLUDE:'source/String.bi'
'$INCLUDE:'source/Time.bi'

DIM emu AS ANSIPrint
ANSIPrint_Create emu, 20, 3
ANSIPrint_SetMusicEnabled emu, _FALSE

DIM ok AS _BYTE
ok = ANSIPrint_Write(emu, _CHR_ESC + "]2;Demo Title" + CHR$(7))
ok = ANSIPrint_Write(emu, _CHR_ESC + "[MNT150L4O3CDEF" + CHR$(14))
ok = ANSIPrint_Write(emu, "Row1" + _STR_CRLF + "Row2" + _STR_CRLF + "Row3" + _STR_CRLF + _CHR_ESC + "[31mRow4")
ok = ANSIPrint_Write(emu, _CHR_ESC + "[6n")

DIM cell AS ANSIPrint_Cell
ANSIPrint_GetCell emu, 1, 3, cell

DIM sbCell AS ANSIPrint_Cell
ANSIPrint_GetScrollbackCell emu, 1, 1, sbCell

PRINT "Title:      "; ANSIPrint_GetWindowTitle(emu)
PRINT "Music buf:  "; ANSIPrint_GetMusicBuffer(emu)
PRINT "Row 3:      "; _TRIM$(ANSIPrint_GetRowText(emu, 3))
PRINT "Cell fg:    "; cell.fgColor
PRINT "Scrollback: "; ANSIPrint_GetScrollbackCount(emu); " row(s), first ch="; CHR$(sbCell.ch)
PRINT "DSR reply:  "; ANSIPrint_GetResponse(emu)
SYSTEM

'$INCLUDE:'source/ANSIPrint.bm'
'$INCLUDE:'source/Asc.bm'
'$INCLUDE:'source/SAUCE.bm'
'$INCLUDE:'source/String.bm'
'$INCLUDE:'source/Time.bm'
```

### 5. Configuring ANSI Music and iCE Colors

```qb64
_DEFINE A-Z AS LONG
OPTION _EXPLICIT
OPTION BASE 1
'$STATIC

'$INCLUDE:'source/ANSIPrint.bi'
'$INCLUDE:'source/Asc.bi'
'$INCLUDE:'source/SAUCE.bi'
'$INCLUDE:'source/String.bi'
'$INCLUDE:'source/Time.bi'

DIM screenImg AS LONG: screenImg = _NEWIMAGE(640, 400, 32)
SCREEN screenImg
_FONT 16

DIM emu AS ANSIPrint
ANSIPrint_Create emu, 80, 25

' ANSI Music is enabled by default; disable per instance when silent playback is desired
ANSIPrint_SetMusicEnabled emu, _FALSE

' Disable iCE colors so SGR 5/6 blinks text on a 500 ms cycle instead of bright backgrounds
ANSIPrint_SetIceColors emu, _FALSE

DIM ok AS _BYTE
ok = ANSIPrint_Write(emu, _CHR_ESC + "[5;33;44m Blinking Yellow on Blue " + _CHR_ESC + "[0m")

DO
    ANSIPrint_UpdateBlink emu
    IF ANSIPrint_IsDirty(emu) THEN ANSIPrint_Render emu, screenImg, 1, 1
    _LIMIT 60
LOOP UNTIL _KEYHIT = _KEY_ESC
SYSTEM

'$INCLUDE:'source/ANSIPrint.bm'
'$INCLUDE:'source/Asc.bm'
'$INCLUDE:'source/SAUCE.bm'
'$INCLUDE:'source/String.bm'
'$INCLUDE:'source/Time.bm'
```

### 6. Reading, Modifying, Writing, and Removing SAUCE Metadata

```qb64
_DEFINE A-Z AS LONG
OPTION _EXPLICIT
OPTION BASE 1
'$STATIC

$CONSOLE:ONLY

'$INCLUDE:'source/Asc.bi'
'$INCLUDE:'source/SAUCE.bi'
'$INCLUDE:'source/String.bi'

DIM buf AS STRING: buf = "Hello ANSI world!"
DIM rec AS SAUCE

SAUCE_Initialize rec
SAUCE_SetTitle rec, "Sample Art"
SAUCE_SetAuthor rec, "Artist"
SAUCE_SetGroup rec, "DemoGroup"
SAUCE_SetDataType rec, SAUCE_DATATYPE_CHARACTER
SAUCE_SetFileType rec, SAUCE_FILETYPE_CHARACTER_ANSI
SAUCE_SetTypeInfo1 rec, 80
SAUCE_SetTypeInfo2 rec, 25
SAUCE_SetTypeFlags rec, SAUCE_ANSIFLAG_NONBLINK ' Bit 0 = iCE colors (non-blink)
SAUCE_SetTypeInfoString rec, "IBM VGA"
SAUCE_SetComment rec, 1, "Created with ANSI Print 64"

SAUCE_Write rec, buf
PRINT "Has SAUCE: "; SAUCE_IsPresent(buf)

DIM parsed AS SAUCE
IF SAUCE_Read(buf, parsed) THEN
    PRINT "Version:   "; SAUCE_GetVersion(parsed)
    PRINT "Title:     "; SAUCE_GetTitle(parsed)
    PRINT "Size:      "; SAUCE_GetTypeInfo1(parsed); "x"; SAUCE_GetTypeInfo2(parsed)
    PRINT "Comment 1: "; SAUCE_GetComment(parsed, 1)
END IF

SAUCE_Remove buf
PRINT "After remove, has SAUCE: "; SAUCE_IsPresent(buf); " body="; buf
SYSTEM

'$INCLUDE:'source/Asc.bm'
'$INCLUDE:'source/SAUCE.bm'
'$INCLUDE:'source/String.bm'
```
