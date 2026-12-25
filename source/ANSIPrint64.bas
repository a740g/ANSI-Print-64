'-----------------------------------------------------------------------------------------------------------------------
' QB64-PE ANSI and ANSImation viewer
' Copyright (c) 2026 Samuel Gomes
'-----------------------------------------------------------------------------------------------------------------------

_DEFINE A-Z AS LONG
OPTION _EXPLICIT
OPTION BASE 1
'$STATIC

$VERSIONINFO:CompanyName='Samuel Gomes'
$VERSIONINFO:FileDescription='ANSI Print 64 executable'
$VERSIONINFO:InternalName='ANSIPrint64'
$VERSIONINFO:LegalCopyright='Copyright (c) 2026, Samuel Gomes'
$VERSIONINFO:LegalTrademarks='All trademarks are property of their respective owners'
$VERSIONINFO:OriginalFilename='ANSIPrint64.exe'
$VERSIONINFO:ProductName='ANSI Print 64'
$VERSIONINFO:Web='https://github.com/a740g'
$VERSIONINFO:Comments='https://github.com/a740g'
$VERSIONINFO:FILEVERSION#=5,1,0,0
$VERSIONINFO:PRODUCTVERSION#=5,1,0,0
$EXEICON:'./ANSIPrint64.ico'

$RESIZE:SMOOTH

$COLOR:32

'$INCLUDE:'ANSIPrint.bi'
'$INCLUDE:'Args.bi'
'$INCLUDE:'Asc.bi'
'$INCLUDE:'Pathname.bi'
'$INCLUDE:'SAUCE.bi'
'$INCLUDE:'String.bi'
'$INCLUDE:'Time.bi'

CONST __APP_NAME = "ANSI Print 64"
CONST __APP_VERSION_TEXT = "v5.1.0"
CONST __APP_UI_WIDTH_MAX& = 999&
CONST __APP_CANVAS_WIDTH_MIN& = 1&
CONST __APP_UI_HEIGHT_MAX& = 999&
CONST __APP_CANVAS_HEIGHT_MIN& = 1&
CONST __APP_CANVAS_WIDTH_DEFAULT& = 80&
CONST __APP_CANVAS_HEIGHT_DEFAULT& = 25&
CONST __APP_CANVAS_FONT_DEFAULT& = 16&
CONST __APP_CANVAS_FONT_ALT& = 8&
CONST __APP_CANVAS_FONT_EGA& = 14&
CONST __APP_ANSI_CPS_DEFAULT& = 3600&
CONST __APP_UI_CPS_MAX& = 99999&
CONST __APP_ANSI_CPS_MIN& = 0&
CONST __APP_ANSI_CPS_STEP& = 10&
CONST __APP_ANSI_CPS_BIG_STEP& = 100&
CONST __APP_UPDATES_PER_SECOND& = 60&
CONST __APP_MAX_FRAME_MS~&& = 100~&&
CONST __APP_EDIT_BLINK_MS~&& = 500~&&
CONST __APP_BAUD_PRESET_COUNT& = 9&
CONST __APP_FONT_PRESET_COUNT& = 3&
CONST __APP_SCROLL_PRESET_COUNT& = 5&
CONST __APP_CELL_WIDTH& = 8&
CONST __APP_MENU_COLS& = 80&
CONST __APP_MENU_ROWS& = 25&

' Render targets
CONST __APP_RENDER_GFX32~%% = 0~%%
CONST __APP_RENDER_TEXT0~%% = 1~%%

' Stream cursor options
CONST __APP_CURSOR_UNDERLINE~%% = 0~%%
CONST __APP_CURSOR_BLOCK~%% = 1~%%
CONST __APP_CURSOR_BAR~%% = 2~%%
CONST __APP_CURSOR_HIDDEN~%% = 3~%%

' Program events
CONST __APP_EVENT_NONE%% = 0%%
CONST __APP_EVENT_QUIT%% = 1%%
CONST __APP_EVENT_CMDS%% = 2%%
CONST __APP_EVENT_LOAD%% = 3%%
CONST __APP_EVENT_DROP%% = 4%%
CONST __APP_EVENT_DRAW%% = 5%%

' TUI focusable item IDs (1..6 left panel, 7..13 right panel, 14..17 buttons, 18 drop zone)
CONST __APP_ITEM_WIDTH& = 1&
CONST __APP_ITEM_HEIGHT& = 2&
CONST __APP_ITEM_FONT& = 3&
CONST __APP_ITEM_RENDER& = 4&
CONST __APP_ITEM_CURSOR& = 5&
CONST __APP_ITEM_CURBLINK& = 6&
CONST __APP_ITEM_SPEED& = 7&
CONST __APP_ITEM_MUSIC& = 8&
CONST __APP_ITEM_SAUCE& = 9&
CONST __APP_ITEM_ICE& = 10&
CONST __APP_ITEM_SCROLLBACK& = 11&
CONST __APP_ITEM_AUTOWRAP& = 12&
CONST __APP_ITEM_SCROLL& = 13&
CONST __APP_ITEM_BTN_OPEN& = 14&
CONST __APP_ITEM_BTN_RESET& = 15&
CONST __APP_ITEM_BTN_HELP& = 16&
CONST __APP_ITEM_BTN_QUIT& = 17&
CONST __APP_ITEM_DROPZONE& = 18&
CONST __APP_ITEM_FOCUS_COUNT& = 17&

' TUI hit-test parts
CONST __APP_PART_NONE~%% = 0~%%
CONST __APP_PART_LEFT~%% = 1~%%
CONST __APP_PART_VALUE~%% = 2~%%
CONST __APP_PART_RIGHT~%% = 3~%%
CONST __APP_PART_ROW~%% = 4~%%

' TUI layout geometry (1-based character cells in 80x25 menu)
CONST __APP_LEFT_BOX_COL& = 3&
CONST __APP_LEFT_BOX_W& = 37&
CONST __APP_LEFT_LABEL_COL& = 5&
CONST __APP_LEFT_CTRL_COL& = 22&
CONST __APP_RIGHT_BOX_COL& = 42&
CONST __APP_RIGHT_BOX_W& = 36&
CONST __APP_RIGHT_LABEL_COL& = 44&
CONST __APP_RIGHT_CTRL_COL& = 60&
CONST __APP_PANEL_TOP_ROW& = 2&
CONST __APP_PANEL_H& = 10&
CONST __APP_FIRST_ITEM_ROW& = 4&
CONST __APP_VALUE_W& = 11&
CONST __APP_DROP_COL& = 3&
CONST __APP_DROP_ROW& = 13&
CONST __APP_DROP_W& = 75&
CONST __APP_DROP_H& = 4&
CONST __APP_BTN_ROW& = 19&
CONST __APP_BTN_OPEN_COL& = 12&
CONST __APP_BTN_OPEN_CAPTION = " Open File(s)... "
CONST __APP_BTN_RESET_COL& = 35&
CONST __APP_BTN_RESET_CAPTION = " Reset "
CONST __APP_BTN_HELP_COL& = 48&
CONST __APP_BTN_HELP_CAPTION = " Help "
CONST __APP_BTN_QUIT_COL& = 60&
CONST __APP_BTN_QUIT_CAPTION = " Quit "

' Classic DOS/BBS 16-color VGA palette
CONST __APP_COL_BLACK~& = _RGB32(0, 0, 0)
CONST __APP_COL_BLUE~& = _RGB32(0, 0, 170)
CONST __APP_COL_CYAN~& = _RGB32(0, 170, 170)
CONST __APP_COL_DARKCYAN~& = _RGB32(0, 120, 120)
CONST __APP_COL_HOVERBLUE~& = _RGB32(0, 85, 170)
CONST __APP_COL_RED~& = _RGB32(170, 0, 0)
CONST __APP_COL_GRAY~& = _RGB32(170, 170, 170)
CONST __APP_COL_DKGRAY~& = _RGB32(85, 85, 85)
CONST __APP_COL_LTGREEN~& = _RGB32(85, 255, 85)
CONST __APP_COL_LTCYAN~& = _RGB32(85, 255, 255)
CONST __APP_COL_LTRED~& = _RGB32(255, 85, 85)
CONST __APP_COL_YELLOW~& = _RGB32(255, 255, 85)
CONST __APP_COL_WHITE~& = _RGB32(255, 255, 255)

' Key codes
CONST __APP_KEY_BS& = 8&
CONST __APP_KEY_TAB& = 9&
CONST __APP_KEY_ENTER& = 13&
CONST __APP_KEY_SPACE& = _ASC_SPACE
CONST __APP_KEY_PLUS& = _ASC_PLUS
CONST __APP_KEY_MINUS& = _ASC_MINUS
CONST __APP_KEY_EQUAL& = _ASC_EQUAL
CONST __APP_KEY_UNDERSCORE& = _ASC_UNDERSCORE
CONST __APP_KEY_QUESTION& = _ASC_QUESTION
CONST __APP_KEY_UPPER_B& = ASC_UPPER_B
CONST __APP_KEY_LOWER_B& = ASC_LOWER_B
CONST __APP_KEY_UPPER_H& = ASC_UPPER_H
CONST __APP_KEY_LOWER_H& = ASC_LOWER_H
CONST __APP_KEY_UPPER_M& = ASC_UPPER_M
CONST __APP_KEY_LOWER_M& = ASC_LOWER_M
CONST __APP_KEY_UPPER_O& = ASC_UPPER_O
CONST __APP_KEY_LOWER_O& = ASC_LOWER_O
CONST __APP_KEY_UPPER_R& = ASC_UPPER_R
CONST __APP_KEY_LOWER_R& = ASC_LOWER_R
CONST __APP_KEY_HOME& = 18176&
CONST __APP_KEY_PGUP& = 18688&
CONST __APP_KEY_END& = 20224&
CONST __APP_KEY_PGDN& = 20736&
CONST __APP_KEY_SHIFT_DELETE& = 21248&
CONST __APP_KEY_RSHIFT& = 100303&
CONST __APP_KEY_LSHIFT& = 100304&
CONST __APP_KEY_RCTRL& = 100305&
CONST __APP_KEY_LCTRL& = 100306&

TYPE __App_StateData
    canvasImage AS LONG
    canvasCols AS LONG
    canvasRows AS LONG
    viewCols AS LONG
    viewRows AS LONG
    canvasFontSize AS LONG
    ansiCps AS LONG
    musicEnabled AS _BYTE
    useSauce AS _BYTE
    iceColors AS _BYTE
    autoWrap AS _BYTE
    scrollEnabled AS _BYTE
    scrollbackLimit AS LONG
    renderMode AS _UNSIGNED _BYTE
    streamCursorMode AS _UNSIGNED _BYTE
    cursorBlink AS _BYTE
    pendingFiles AS STRING
    ansiEmu AS ANSIPrint
END TYPE

DIM __App_State AS __App_StateData
DIM __App_BaudPresets(1 TO __APP_BAUD_PRESET_COUNT) AS LONG
DIM __App_FontPresets(1 TO __APP_FONT_PRESET_COUNT) AS LONG
DIM __App_ScrollPresets(1 TO __APP_SCROLL_PRESET_COUNT) AS LONG

'-----------------------------------------------------------------------------------------------------------------------
' IMPLEMENTATION INCLUDES
'-----------------------------------------------------------------------------------------------------------------------
'$INCLUDE:'ANSIPrint.bm'
'$INCLUDE:'Args.bm'
'$INCLUDE:'Asc.bm'
'$INCLUDE:'Pathname.bm'
'$INCLUDE:'SAUCE.bm'
'$INCLUDE:'String.bm'
'$INCLUDE:'Time.bm'

'-----------------------------------------------------------------------------------------------------------------------
' PROGRAM ENTRY POINT - Initializes viewer state and dispatches the main event loop.
'-----------------------------------------------------------------------------------------------------------------------
CHDIR _STARTDIR$
__App_BaudPresets(1) = 0
__App_BaudPresets(2) = 240
__App_BaudPresets(3) = 960
__App_BaudPresets(4) = 1440
__App_BaudPresets(5) = 1920
__App_BaudPresets(6) = 2880
__App_BaudPresets(7) = 3840
__App_BaudPresets(8) = 5760
__App_BaudPresets(9) = 11520

__App_FontPresets(1) = 8
__App_FontPresets(2) = 14
__App_FontPresets(3) = 16

__App_ScrollPresets(1) = 0
__App_ScrollPresets(2) = 500
__App_ScrollPresets(3) = 1000
__App_ScrollPresets(4) = 2000
__App_ScrollPresets(5) = 5000

__App_ResetDefaults
_TITLE __App_FormatWelcomeTitle
_ALLOWFULLSCREEN _SQUAREPIXELS , _SMOOTH
_ACCEPTFILEDROP

DIM nextEvent AS _BYTE: nextEvent = __APP_EVENT_CMDS

DO
    SELECT CASE nextEvent
        CASE __APP_EVENT_QUIT
            EXIT DO

        CASE __APP_EVENT_CMDS
            nextEvent = __App_ProcessCommandLine

        CASE __APP_EVENT_LOAD
            nextEvent = __App_ProcessSelectedFiles

        CASE __APP_EVENT_DROP
            nextEvent = __App_ProcessDroppedFiles

        CASE ELSE
            nextEvent = __App_RunWelcomeScreen
    END SELECT
LOOP

IF __App_State.canvasImage < _INVALID_IMAGE _ANDALSO _DISPLAY <> __App_State.canvasImage _ANDALSO _DEST <> __App_State.canvasImage _ANDALSO _SOURCE <> __App_State.canvasImage THEN
    _FREEIMAGE __App_State.canvasImage
END IF
SYSTEM

''' @brief Restores all viewer and emulator options to their factory defaults.
SUB __App_ResetDefaults ()
    SHARED __App_State AS __App_StateData

    __App_State.canvasCols = __APP_CANVAS_WIDTH_DEFAULT
    __App_State.canvasRows = __APP_CANVAS_HEIGHT_DEFAULT
    __App_State.canvasFontSize = __APP_CANVAS_FONT_DEFAULT
    __App_State.ansiCps = __APP_ANSI_CPS_DEFAULT
    __App_State.musicEnabled = _TRUE
    __App_State.useSauce = _TRUE
    __App_State.iceColors = _TRUE
    __App_State.autoWrap = _TRUE
    __App_State.scrollEnabled = _TRUE
    __App_State.scrollbackLimit = 0
    __App_State.renderMode = __APP_RENDER_GFX32
    __App_State.streamCursorMode = __APP_CURSOR_UNDERLINE
    __App_State.cursorBlink = _TRUE
END SUB

''' @brief Computes how many raw stream bytes to feed for a frame using fractional accumulation and clamping.
''' @param elapsedMs Milliseconds elapsed since the previous frame.
''' @param cps Target bytes per second (<= 0 indicates unlimited speed).
''' @param byteBudget Fractional byte accumulator carried across frames.
''' @return Whole number of bytes to consume during this frame.
FUNCTION __App_CalcBytesToFeed (elapsedMs AS _UNSIGNED _INTEGER64, cps AS LONG, byteBudget AS DOUBLE) AS LONG
    IF cps <= 0 THEN
        __App_CalcBytesToFeed = _LONG_MAX
        EXIT FUNCTION
    END IF

    DIM clampedMs AS _UNSIGNED _INTEGER64: clampedMs = elapsedMs
    IF clampedMs > __APP_MAX_FRAME_MS THEN clampedMs = __APP_MAX_FRAME_MS

    byteBudget = byteBudget + (clampedMs * cps) / 1000#
    DIM wholeBytes AS LONG: wholeBytes = INT(byteBudget)
    IF wholeBytes > 0 THEN byteBudget = byteBudget - wholeBytes
    __App_CalcBytesToFeed = wholeBytes
END FUNCTION

''' @brief Cycles to the next classic BBS baud preset (bytes/sec, 8N1).
''' @param currentCps Current speed in bytes per second.
''' @return Next preset speed in bytes per second.
FUNCTION __App_NextBaudPreset (currentCps AS LONG) AS LONG
    SHARED __App_BaudPresets() AS LONG

    DIM i AS LONG
    FOR i = 1 TO __APP_BAUD_PRESET_COUNT
        IF __App_BaudPresets(i) > currentCps THEN
            __App_NextBaudPreset = __App_BaudPresets(i)
            EXIT FUNCTION
        END IF
    NEXT i
    __App_NextBaudPreset = __App_BaudPresets(1)
END FUNCTION

''' @brief Returns the music ON/OFF status text.
''' @return "ON" when musicEnabled is _TRUE, otherwise "OFF".
FUNCTION __App_MusicLabel () AS STRING
    SHARED __App_State AS __App_StateData

    IF __App_State.musicEnabled THEN
        __App_MusicLabel = "ON"
    ELSE
        __App_MusicLabel = "OFF"
    END IF
END FUNCTION

''' @brief Returns the display name for a render mode value.
''' @param mode One of the __APP_RENDER_* constants.
''' @return Short display label.
FUNCTION __App_RenderModeLabel (mode AS _UNSIGNED _BYTE) AS STRING
    IF mode = __APP_RENDER_TEXT0 THEN
        __App_RenderModeLabel = "SCREEN 0"
    ELSE
        __App_RenderModeLabel = "32bpp GFX"
    END IF
END FUNCTION

''' @brief Returns the display name for a stream cursor option.
''' @param mode One of the __APP_CURSOR_* constants.
''' @return Short display label.
FUNCTION __App_CursorModeLabel (mode AS _UNSIGNED _BYTE) AS STRING
    SELECT CASE mode
        CASE __APP_CURSOR_BLOCK
            __App_CursorModeLabel = "Block"
        CASE __APP_CURSOR_BAR
            __App_CursorModeLabel = "Bar"
        CASE __APP_CURSOR_HIDDEN
            __App_CursorModeLabel = "Hidden"
        CASE ELSE
            __App_CursorModeLabel = "Underline"
    END SELECT
END FUNCTION

''' @brief Formats the main menu window title.
''' @return Window title string.
FUNCTION __App_FormatWelcomeTitle () AS STRING
    __App_FormatWelcomeTitle = __APP_NAME + " " + __APP_VERSION_TEXT + " - " + _OS$
END FUNCTION

''' @brief Formats the viewer window title including playback, music, mode, speed, OSC title, and viewport slice.
''' @param fileName Base file name being viewed.
''' @param oscTitle Optional title set by OSC 0/2.
''' @param artCols Effective art width in columns.
''' @param artRows Effective art height in rows.
''' @param isDone _TRUE once EOF has been reached.
''' @param isPaused _TRUE while streaming is paused.
''' @param viewLeftCol 1-based leftmost visible column.
''' @param viewTopRow 1-based topmost visible row (<= 0 when scrolled into scrollback).
''' @param scrollCount Number of rows currently in scrollback history.
''' @return Formatted window title string.
FUNCTION __App_FormatViewerTitle (fileName AS STRING, oscTitle AS STRING, artCols AS LONG, artRows AS LONG, isDone AS _BYTE, isPaused AS _BYTE, viewLeftCol AS LONG, viewTopRow AS LONG, scrollCount AS LONG) AS STRING
    SHARED __App_State AS __App_StateData

    DIM label AS STRING: label = fileName
    IF LEN(oscTitle) > 0 THEN label = oscTitle + " (" + fileName + ")"

    DIM speedText AS STRING
    IF __App_State.ansiCps <= 0 THEN
        speedText = "MAX"
    ELSE
        speedText = _TOSTR$(__App_State.ansiCps) + " B/s"
    END IF

    DIM stateText AS STRING
    IF isDone THEN
        stateText = "ESC to EXIT"
    ELSEIF isPaused THEN
        stateText = "PAUSED"
    ELSE
        stateText = speedText
    END IF

    DIM modeTag AS STRING
    IF __App_State.renderMode = __APP_RENDER_TEXT0 THEN modeTag = " | TEXT0"
    IF NOT __App_State.scrollEnabled THEN modeTag = modeTag + " | NoScroll"

    DIM title AS STRING
    title = __APP_NAME + " - [" + stateText + " | Music: " + __App_MusicLabel + modeTag + "] - " + label

    DIM isOversized AS _BYTE
    isOversized = (artCols > __App_State.viewCols _ORELSE artRows > __App_State.viewRows _ORELSE viewTopRow < 1 _ORELSE scrollCount > 0)
    IF isOversized THEN
        DIM viewRight AS LONG: viewRight = viewLeftCol + __App_State.viewCols - 1
        DIM viewBottom AS LONG: viewBottom = viewTopRow + __App_State.viewRows - 1
        title = title + " [col " + _TOSTR$(viewLeftCol) + ".." + _TOSTR$(viewRight) + "/" + _TOSTR$(artCols) + _
            ", row " + _TOSTR$(viewTopRow) + ".." + _TOSTR$(viewBottom) + "/" + _TOSTR$(artRows) + "]"
    END IF

    __App_FormatViewerTitle = title
END FUNCTION

''' @brief Recreates the viewer display image fitted safely within desktop dimensions.
''' @param artCols Effective art width in columns.
''' @param artRows Effective art height in rows.
''' @param fontSize Effective font height in pixels (8, 14, or 16).
SUB __App_SetupCanvas (artCols AS LONG, artRows AS LONG, fontSize AS LONG)
    SHARED __App_State AS __App_StateData

    DIM oldCanvas AS LONG: oldCanvas = __App_State.canvasImage

    DIM effCols AS LONG: effCols = artCols
    IF effCols < __APP_CANVAS_WIDTH_MIN THEN effCols = __APP_CANVAS_WIDTH_MIN
    DIM effRows AS LONG: effRows = artRows
    IF effRows < __APP_CANVAS_HEIGHT_MIN THEN effRows = __APP_CANVAS_HEIGHT_MIN

    DIM cellH AS LONG: cellH = fontSize
    IF cellH <> __APP_CANVAS_FONT_ALT _ANDALSO cellH <> __APP_CANVAS_FONT_EGA THEN cellH = __APP_CANVAS_FONT_DEFAULT

    DIM maxWinW AS LONG: maxWinW = (_DESKTOPWIDTH * 9) \ 10
    DIM maxWinH AS LONG: maxWinH = (_DESKTOPHEIGHT * 9) \ 10
    IF maxWinW < __APP_CELL_WIDTH THEN maxWinW = 1024
    IF maxWinH < cellH THEN maxWinH = 768

    DIM vCols AS LONG: vCols = effCols
    IF vCols * __APP_CELL_WIDTH > maxWinW THEN vCols = maxWinW \ __APP_CELL_WIDTH
    IF vCols < 1 THEN vCols = 1

    DIM vRows AS LONG: vRows = effRows
    IF vRows * cellH > maxWinH THEN vRows = maxWinH \ cellH
    IF vRows < 1 THEN vRows = 1

    DIM newCanvas AS LONG
    IF __App_State.renderMode = __APP_RENDER_TEXT0 THEN
        newCanvas = _NEWIMAGE(vCols, vRows, 0)
    ELSE
        newCanvas = _NEWIMAGE(vCols * __APP_CELL_WIDTH, vRows * cellH, 32)
    END IF

    IF newCanvas >= _INVALID_IMAGE THEN
        _MESSAGEBOX __APP_NAME, "Failed to allocate viewport (" + _TOSTR$(vCols) + "x" + _TOSTR$(vRows) + ").", "error"
        vCols = __APP_CANVAS_WIDTH_DEFAULT
        vRows = __APP_CANVAS_HEIGHT_DEFAULT
        cellH = __APP_CANVAS_FONT_DEFAULT
        __App_State.renderMode = __APP_RENDER_GFX32
        newCanvas = _NEWIMAGE(vCols * __APP_CELL_WIDTH, vRows * cellH, 32)
    END IF

    __App_State.viewCols = vCols
    __App_State.viewRows = vRows
    __App_State.canvasImage = newCanvas
    SCREEN __App_State.canvasImage
    _FONT cellH
    LOCATE , , _FALSE

    ' Free the previous canvas only after SCREEN switches away (required when replacing a SCREEN 0 image)
    IF oldCanvas < _INVALID_IMAGE _ANDALSO oldCanvas <> __App_State.canvasImage THEN
        _FREEIMAGE oldCanvas
    END IF
END SUB

''' @brief Fills a character cell rectangle on the 32bpp 8x16 TUI canvas.
''' @param startCol 1-based starting column.
''' @param startRow 1-based starting row.
''' @param rectW Width in columns.
''' @param rectH Height in rows.
''' @param fillByte CP437 byte value to draw.
''' @param fgColor Foreground 32-bit RGB color.
''' @param bgColor Background 32-bit RGB color.
SUB __App_TuiFillRect (startCol AS LONG, startRow AS LONG, rectW AS LONG, rectH AS LONG, fillByte AS _UNSIGNED _BYTE, fgColor AS _UNSIGNED LONG, bgColor AS _UNSIGNED LONG)
    IF rectW <= 0 _ORELSE rectH <= 0 THEN EXIT SUB
    DIM px1 AS LONG: px1 = (startCol - 1) * __APP_CELL_WIDTH
    DIM py1 AS LONG: py1 = (startRow - 1) * __APP_CANVAS_FONT_DEFAULT
    DIM px2 AS LONG: px2 = px1 + rectW * __APP_CELL_WIDTH - 1
    DIM py2 AS LONG: py2 = py1 + rectH * __APP_CANVAS_FONT_DEFAULT - 1
    LINE (px1, py1)-(px2, py2), bgColor, BF

    IF fillByte <> _ASC_SPACE THEN
        DIM rowText AS STRING: rowText = STRING$(rectW, fillByte)
        COLOR fgColor, bgColor
        DIM r AS LONG
        FOR r = 0 TO rectH - 1
            _PRINTSTRING (px1, py1 + r * __APP_CANVAS_FONT_DEFAULT), rowText
        NEXT r
    END IF
END SUB

''' @brief Draws text at a 1-based character cell coordinate with solid background fill.
''' @param startCol 1-based starting column.
''' @param startRow 1-based starting row.
''' @param text Text bytes to render (CP437).
''' @param fgColor Foreground 32-bit RGB color.
''' @param bgColor Background 32-bit RGB color.
SUB __App_TuiText (startCol AS LONG, startRow AS LONG, text AS STRING, fgColor AS _UNSIGNED LONG, bgColor AS _UNSIGNED LONG)
    DIM textLen AS LONG: textLen = LEN(text)
    IF textLen = 0 THEN EXIT SUB
    DIM px1 AS LONG: px1 = (startCol - 1) * __APP_CELL_WIDTH
    DIM py1 AS LONG: py1 = (startRow - 1) * __APP_CANVAS_FONT_DEFAULT
    LINE (px1, py1)-(px1 + textLen * __APP_CELL_WIDTH - 1, py1 + __APP_CANVAS_FONT_DEFAULT - 1), bgColor, BF
    COLOR fgColor, bgColor
    _PRINTSTRING (px1, py1), text
END SUB

''' @brief Draws a CP437 single- or double-line panel box with optional title and drop shadow.
''' @param startCol 1-based left column.
''' @param startRow 1-based top row.
''' @param boxW Box width in columns.
''' @param boxH Box height in rows.
''' @param caption Optional title displayed on the top border.
''' @param isDouble _TRUE for double-line borders, _FALSE for single-line borders.
''' @param borderFg Border foreground color.
''' @param fillBg Box fill and border background color.
''' @param hasShadow _TRUE to draw a 1-cell black drop shadow on right and bottom edges.
SUB __App_TuiBox (startCol AS LONG, startRow AS LONG, boxW AS LONG, boxH AS LONG, caption AS STRING, isDouble AS _BYTE, borderFg AS _UNSIGNED LONG, fillBg AS _UNSIGNED LONG, hasShadow AS _BYTE)
    DIM tl AS _UNSIGNED _BYTE, tr AS _UNSIGNED _BYTE
    DIM bl AS _UNSIGNED _BYTE, br AS _UNSIGNED _BYTE
    DIM hz AS _UNSIGNED _BYTE, vt AS _UNSIGNED _BYTE

    IF isDouble THEN
        tl = 201: tr = 187: bl = 200: br = 188: hz = 205: vt = 186
    ELSE
        tl = 218: tr = 191: bl = 192: br = 217: hz = 196: vt = 179
    END IF

    IF hasShadow THEN
        __App_TuiFillRect startCol + boxW, startRow + 1, 1, boxH, _ASC_SPACE, __APP_COL_BLACK, __APP_COL_BLACK
        __App_TuiFillRect startCol + 1, startRow + boxH, boxW, 1, _ASC_SPACE, __APP_COL_BLACK, __APP_COL_BLACK
    END IF

    __App_TuiFillRect startCol, startRow, boxW, boxH, _ASC_SPACE, borderFg, fillBg

    DIM topLine AS STRING: topLine = CHR$(tl) + STRING$(boxW - 2, hz) + CHR$(tr)
    DIM botLine AS STRING: botLine = CHR$(bl) + STRING$(boxW - 2, hz) + CHR$(br)
    __App_TuiText startCol, startRow, topLine, borderFg, fillBg
    __App_TuiText startCol, startRow + boxH - 1, botLine, borderFg, fillBg

    DIM r AS LONG
    DIM vtStr AS STRING: vtStr = CHR$(vt)
    FOR r = startRow + 1 TO startRow + boxH - 2
        __App_TuiText startCol, r, vtStr, borderFg, fillBg
        __App_TuiText startCol + boxW - 1, r, vtStr, borderFg, fillBg
    NEXT r

    IF LEN(caption) > 0 THEN
        __App_TuiText startCol + 2, startRow, " " + caption + " ", __APP_COL_YELLOW, fillBg
    END IF
END SUB

''' @brief Centers text inside a fixed-width string field.
''' @param text Source text.
''' @param fieldW Target width in characters.
''' @return Centered padded string of length fieldW.
FUNCTION __App_CenterText (text AS STRING, fieldW AS LONG) AS STRING
    IF LEN(text) >= fieldW THEN
        __App_CenterText = LEFT$(text, fieldW)
    ELSE
        DIM padTotal AS LONG: padTotal = fieldW - LEN(text)
        DIM padLeft AS LONG: padLeft = padTotal \ 2
        __App_CenterText = SPACE$(padLeft) + text + SPACE$(padTotal - padLeft)
    END IF
END FUNCTION

''' @brief Draws a classic DOS/Borland push button with hover and pressed drop-shadow animation.
''' @param startCol 1-based left column.
''' @param startRow 1-based button row.
''' @param caption Button text including surrounding spaces.
''' @param isFocused _TRUE when keyboard focus is on this button.
''' @param isHovered _TRUE when the mouse cursor is hovering over this button.
''' @param isPressed _TRUE while mouse button is held down inside this button.
SUB __App_TuiButton (startCol AS LONG, startRow AS LONG, caption AS STRING, isFocused AS _BYTE, isHovered AS _BYTE, isPressed AS _BYTE)
    DIM btnLen AS LONG: btnLen = LEN(caption)
    DIM fg AS _UNSIGNED LONG, bg AS _UNSIGNED LONG

    IF isPressed THEN
        fg = __APP_COL_YELLOW
        bg = __APP_COL_DARKCYAN
        ' Collapse drop shadow and shift button face 1 column right
        __App_TuiText startCol, startRow, " ", __APP_COL_BLACK, __APP_COL_BLUE
        __App_TuiText startCol + 1, startRow, caption, fg, bg
        __App_TuiFillRect startCol + 1, startRow + 1, btnLen, 1, _ASC_SPACE, __APP_COL_BLACK, __APP_COL_BLUE
    ELSE
        IF isHovered THEN
            fg = __APP_COL_WHITE
            bg = __APP_COL_CYAN
        ELSEIF isFocused THEN
            fg = __APP_COL_YELLOW
            bg = __APP_COL_CYAN
        ELSE
            fg = __APP_COL_BLACK
            bg = __APP_COL_GRAY
        END IF

        __App_TuiText startCol, startRow, caption, fg, bg
        __App_TuiText startCol + btnLen, startRow, CHR$(220), __APP_COL_BLACK, __APP_COL_BLUE
        __App_TuiText startCol + 1, startRow + 1, STRING$(btnLen, 223), __APP_COL_BLACK, __APP_COL_BLUE
    END IF
END SUB

''' @brief Formats the label shown inside a setting item's value cell.
''' @param itemIdx Setting item ID (1..12).
''' @param editBuf Current inline edit buffer.
''' @param isEditing _TRUE while editing itemIdx inline.
''' @param editCursorOn _TRUE on the visible phase of the inline edit cursor.
''' @return Display string (padded/centered to __APP_VALUE_W when not editing).
FUNCTION __App_TuiFormatValue (itemIdx AS LONG, editBuf AS STRING, isEditing AS _BYTE, editCursorOn AS _BYTE) AS STRING
    SHARED __App_State AS __App_StateData

    IF isEditing THEN
        DIM editText AS STRING: editText = editBuf
        IF editCursorOn THEN editText = editText + "_" ELSE editText = editText + " "
        __App_TuiFormatValue = __App_CenterText(editText, __APP_VALUE_W)
        EXIT FUNCTION
    END IF

    DIM rawVal AS STRING
    SELECT CASE itemIdx
        CASE __APP_ITEM_WIDTH
            rawVal = _TOSTR$(__App_State.canvasCols)
        CASE __APP_ITEM_HEIGHT
            rawVal = _TOSTR$(__App_State.canvasRows)
        CASE __APP_ITEM_FONT
            rawVal = _TOSTR$(__App_State.canvasFontSize) + " px"
        CASE __APP_ITEM_RENDER
            rawVal = __App_RenderModeLabel(__App_State.renderMode)
        CASE __APP_ITEM_CURSOR
            rawVal = __App_CursorModeLabel(__App_State.streamCursorMode)
        CASE __APP_ITEM_CURBLINK
            IF __App_State.cursorBlink THEN rawVal = "[ON]" ELSE rawVal = "[OFF]"
        CASE __APP_ITEM_SPEED
            IF __App_State.ansiCps <= 0 THEN rawVal = "Unlimited" ELSE rawVal = _TOSTR$(__App_State.ansiCps)
        CASE __APP_ITEM_MUSIC
            IF __App_State.musicEnabled THEN rawVal = "[ON]" ELSE rawVal = "[OFF]"
        CASE __APP_ITEM_SAUCE
            IF __App_State.useSauce THEN rawVal = "[ON]" ELSE rawVal = "[OFF]"
        CASE __APP_ITEM_ICE
            IF __App_State.iceColors THEN rawVal = "[ON]" ELSE rawVal = "[OFF]"
        CASE __APP_ITEM_SCROLLBACK
            IF __App_State.scrollbackLimit <= 0 THEN rawVal = "Unlimited" ELSE rawVal = _TOSTR$(__App_State.scrollbackLimit)
        CASE __APP_ITEM_AUTOWRAP
            IF __App_State.autoWrap THEN rawVal = "[ON]" ELSE rawVal = "[OFF]"
        CASE __APP_ITEM_SCROLL
            IF __App_State.scrollEnabled THEN rawVal = "[ON]" ELSE rawVal = "[OFF]"
    END SELECT

    __App_TuiFormatValue = __App_CenterText(rawVal, __APP_VALUE_W)
END FUNCTION

''' @brief Returns _TRUE if itemIdx represents a Boolean toggle option.
''' @param itemIdx Menu item ID.
''' @return _TRUE for toggle items, otherwise _FALSE.
FUNCTION __App_TuiIsBoolItem (itemIdx AS LONG) AS _BYTE
    SELECT CASE itemIdx
        CASE __APP_ITEM_CURBLINK, __APP_ITEM_MUSIC, __APP_ITEM_SAUCE, __APP_ITEM_ICE, __APP_ITEM_AUTOWRAP, __APP_ITEM_SCROLL
            __App_TuiIsBoolItem = _TRUE
    END SELECT
END FUNCTION

''' @brief Returns _TRUE if itemIdx supports direct inline numeric editing.
''' @param itemIdx Menu item ID.
''' @return _TRUE for Width, Height, and Speed.
FUNCTION __App_TuiIsNumericItem (itemIdx AS LONG) AS _BYTE
    SELECT CASE itemIdx
        CASE __APP_ITEM_WIDTH, __APP_ITEM_HEIGHT, __APP_ITEM_SPEED
            __App_TuiIsNumericItem = _TRUE
    END SELECT
END FUNCTION

''' @brief Returns the maximum digit length allowed when editing a numeric item inline.
''' @param itemIdx Numeric item ID.
''' @return Max digits (3 for Width/Height, 5 for Speed).
FUNCTION __App_TuiMaxDigits (itemIdx AS LONG) AS LONG
    IF itemIdx = __APP_ITEM_SPEED THEN
        __App_TuiMaxDigits = 5
    ELSE
        __App_TuiMaxDigits = 3
    END IF
END FUNCTION

''' @brief Returns the context-sensitive hint line for the focused menu item.
''' @param itemIdx Focus item ID (1..16).
''' @param isEditing _TRUE while inline numeric editing is active.
''' @return Hint text fit within 71 characters.
FUNCTION __App_TuiHintForItem (itemIdx AS LONG, isEditing AS _BYTE) AS STRING
    IF isEditing THEN
        __App_TuiHintForItem = "Type digits, Backspace deletes, Enter applies, Esc cancels edit."
        EXIT FUNCTION
    END IF

    SELECT CASE itemIdx
        CASE __APP_ITEM_WIDTH
            __App_TuiHintForItem = "Default grid width (1-999 cols). Shift+Left/Right steps by 10."
        CASE __APP_ITEM_HEIGHT
            __App_TuiHintForItem = "Default grid height (1-999 rows). Shift+Left/Right steps by 10."
        CASE __APP_ITEM_FONT
            __App_TuiHintForItem = "Default CP437 VGA/EGA font height (8, 14, or 16 px)."
        CASE __APP_ITEM_RENDER
            __App_TuiHintForItem = "32bpp GFX (RGB/256/attrs) or native SCREEN 0 (16-color text)."
        CASE __APP_ITEM_CURSOR
            __App_TuiHintForItem = "Cursor shown while streaming (automatically hidden at EOF)."
        CASE __APP_ITEM_CURBLINK
            __App_TuiHintForItem = "Enable 500 ms cursor blinking during streaming."
        CASE __APP_ITEM_SPEED
            __App_TuiHintForItem = "Raw bytes/sec (0=Unlimited). B cycles baud; Shift steps by 100."
        CASE __APP_ITEM_MUSIC
            __App_TuiHintForItem = "Play sanitized ANSI Music (ESC[M...SO, defaults to MB) and BEL."
        CASE __APP_ITEM_SAUCE
            __App_TuiHintForItem = "Use SAUCE metadata (size/font/iCE). OFF forces menu defaults."
        CASE __APP_ITEM_ICE
            __App_TuiHintForItem = "ON: SGR 5/6 selects bright bg. OFF: classic 500 ms text blink."
        CASE __APP_ITEM_SCROLLBACK
            __App_TuiHintForItem = "Max evicted rows kept for PgUp/Ctrl+Home (0 = Unlimited)."
        CASE __APP_ITEM_AUTOWRAP
            __App_TuiHintForItem = "Default DECAWM (?7) right-margin deferred wrapping state."
        CASE __APP_ITEM_SCROLL
            __App_TuiHintForItem = "ON: standard LF scroll. OFF: clamp at bottom (ACiDView ANSImation)."
        CASE __APP_ITEM_BTN_OPEN
            __App_TuiHintForItem = "Open one or more .ANS/.ASC/.DIZ/.NFO/.TXT files (hotkey: F1 / O)."
        CASE __APP_ITEM_BTN_RESET
            __App_TuiHintForItem = "Restore all display and emulation settings to defaults (R)."
        CASE __APP_ITEM_BTN_HELP
            __App_TuiHintForItem = "Show all main menu and viewer keyboard controls (hotkey: H / ?)."
        CASE __APP_ITEM_BTN_QUIT
            __App_TuiHintForItem = "Exit ANSI Print 64 (hotkey: Esc)."
        CASE ELSE
            __App_TuiHintForItem = "Use arrows/Tab or mouse to configure options."
    END SELECT
END FUNCTION

''' @brief Commits an inline numeric edit buffer to the matching option in __App_State.
''' @param itemIdx Numeric item ID.
''' @param editBuf Digit string typed by the user.
SUB __App_TuiCommitEdit (itemIdx AS LONG, editBuf AS STRING)
    SHARED __App_State AS __App_StateData

    DIM parsedVal AS LONG: parsedVal = VAL(editBuf)
    SELECT CASE itemIdx
        CASE __APP_ITEM_WIDTH
            __App_State.canvasCols = _CLAMP(parsedVal, __APP_CANVAS_WIDTH_MIN, __APP_UI_WIDTH_MAX)
        CASE __APP_ITEM_HEIGHT
            __App_State.canvasRows = _CLAMP(parsedVal, __APP_CANVAS_HEIGHT_MIN, __APP_UI_HEIGHT_MAX)
        CASE __APP_ITEM_SPEED
            __App_State.ansiCps = _CLAMP(parsedVal, __APP_ANSI_CPS_MIN, __APP_UI_CPS_MAX)
    END SELECT
END SUB

''' @brief Cycles an index in 1..presetCount forward or backward with wrap-around.
''' @param presets() Preset values array.
''' @param presetCount Number of presets in the array.
''' @param currentVal Current value to match.
''' @param stepDir +1 to move forward, -1 to move backward.
''' @return Next preset value.
FUNCTION __App_CyclePreset (presets() AS LONG, presetCount AS LONG, currentVal AS LONG, stepDir AS LONG) AS LONG
    DIM foundIdx AS LONG: foundIdx = 1
    DIM i AS LONG
    FOR i = 1 TO presetCount
        IF presets(i) = currentVal THEN
            foundIdx = i
            EXIT FOR
        END IF
    NEXT i

    IF stepDir >= 0 THEN
        foundIdx = foundIdx + 1
        IF foundIdx > presetCount THEN foundIdx = 1
    ELSE
        foundIdx = foundIdx - 1
        IF foundIdx < 1 THEN foundIdx = presetCount
    END IF

    __App_CyclePreset = presets(foundIdx)
END FUNCTION

''' @brief Steps, cycles, or toggles a setting item.
''' @param itemIdx Setting item ID (1..12).
''' @param stepDir Direction (-1 previous/decrease, +1 next/increase).
''' @param isBigStep _TRUE when Shift is held for larger numeric jumps.
SUB __App_TuiStepItem (itemIdx AS LONG, stepDir AS LONG, isBigStep AS _BYTE)
    SHARED __App_State AS __App_StateData
    SHARED __App_FontPresets() AS LONG
    SHARED __App_ScrollPresets() AS LONG

    DIM delta AS LONG
    SELECT CASE itemIdx
        CASE __APP_ITEM_WIDTH
            IF isBigStep THEN delta = 10 ELSE delta = 1
            __App_State.canvasCols = _CLAMP(__App_State.canvasCols + delta * stepDir, __APP_CANVAS_WIDTH_MIN, __APP_UI_WIDTH_MAX)

        CASE __APP_ITEM_HEIGHT
            IF isBigStep THEN delta = 10 ELSE delta = 1
            __App_State.canvasRows = _CLAMP(__App_State.canvasRows + delta * stepDir, __APP_CANVAS_HEIGHT_MIN, __APP_UI_HEIGHT_MAX)

        CASE __APP_ITEM_FONT
            __App_State.canvasFontSize = __App_CyclePreset(__App_FontPresets(), __APP_FONT_PRESET_COUNT, __App_State.canvasFontSize, stepDir)

        CASE __APP_ITEM_RENDER
            IF __App_State.renderMode = __APP_RENDER_GFX32 THEN
                __App_State.renderMode = __APP_RENDER_TEXT0
            ELSE
                __App_State.renderMode = __APP_RENDER_GFX32
            END IF

        CASE __APP_ITEM_CURSOR
            DIM cMode AS LONG: cMode = __App_State.streamCursorMode + stepDir
            IF cMode < 0 THEN cMode = 3
            IF cMode > 3 THEN cMode = 0
            __App_State.streamCursorMode = cMode

        CASE __APP_ITEM_CURBLINK
            __App_State.cursorBlink = NOT __App_State.cursorBlink

        CASE __APP_ITEM_SPEED
            IF isBigStep THEN delta = __APP_ANSI_CPS_BIG_STEP ELSE delta = __APP_ANSI_CPS_STEP
            __App_State.ansiCps = _CLAMP(__App_State.ansiCps + delta * stepDir, __APP_ANSI_CPS_MIN, __APP_UI_CPS_MAX)

        CASE __APP_ITEM_MUSIC
            __App_State.musicEnabled = NOT __App_State.musicEnabled

        CASE __APP_ITEM_SAUCE
            __App_State.useSauce = NOT __App_State.useSauce

        CASE __APP_ITEM_ICE
            __App_State.iceColors = NOT __App_State.iceColors

        CASE __APP_ITEM_SCROLLBACK
            __App_State.scrollbackLimit = __App_CyclePreset(__App_ScrollPresets(), __APP_SCROLL_PRESET_COUNT, __App_State.scrollbackLimit, stepDir)

        CASE __APP_ITEM_AUTOWRAP
            __App_State.autoWrap = NOT __App_State.autoWrap

        CASE __APP_ITEM_SCROLL
            __App_State.scrollEnabled = NOT __App_State.scrollEnabled
    END SELECT
END SUB

''' @brief Hit-tests a 1-based character cell coordinate against menu rows, steppers, drop zone, and buttons.
''' @param mouseCol 1-based mouse column.
''' @param mouseRow 1-based mouse row.
''' @param outItem Matched item ID (0 if none).
''' @param outPart Matched part (__APP_PART_*).
SUB __App_TuiHitTest (mouseCol AS LONG, mouseRow AS LONG, outItem AS LONG, outPart AS _UNSIGNED _BYTE)
    outItem = 0
    outPart = __APP_PART_NONE

    ' Left panel items (1..6) and right panel items (7..13)
    IF mouseRow >= __APP_FIRST_ITEM_ROW _ANDALSO mouseRow <= __APP_FIRST_ITEM_ROW + 6 THEN
        IF mouseRow <= __APP_FIRST_ITEM_ROW + 5 _ANDALSO mouseCol >= __APP_LEFT_BOX_COL + 1 _ANDALSO mouseCol <= __APP_LEFT_BOX_COL + __APP_LEFT_BOX_W - 2 THEN
            outItem = mouseRow - __APP_FIRST_ITEM_ROW + 1
            IF mouseCol >= __APP_LEFT_CTRL_COL - 1 _ANDALSO mouseCol <= __APP_LEFT_CTRL_COL + 1 THEN
                outPart = __APP_PART_LEFT
            ELSEIF mouseCol >= __APP_LEFT_CTRL_COL + 2 _ANDALSO mouseCol <= __APP_LEFT_CTRL_COL + 2 + __APP_VALUE_W - 1 THEN
                outPart = __APP_PART_VALUE
            ELSEIF mouseCol >= __APP_LEFT_CTRL_COL + 2 + __APP_VALUE_W _ANDALSO mouseCol <= __APP_LEFT_CTRL_COL + 4 + __APP_VALUE_W THEN
                outPart = __APP_PART_RIGHT
            ELSE
                outPart = __APP_PART_ROW
            END IF
            EXIT SUB
        END IF

        ' Right panel items (7..13)
        IF mouseCol >= __APP_RIGHT_BOX_COL + 1 _ANDALSO mouseCol <= __APP_RIGHT_BOX_COL + __APP_RIGHT_BOX_W - 2 THEN
            outItem = mouseRow - __APP_FIRST_ITEM_ROW + 7
            IF mouseCol >= __APP_RIGHT_CTRL_COL - 1 _ANDALSO mouseCol <= __APP_RIGHT_CTRL_COL + 1 THEN
                outPart = __APP_PART_LEFT
            ELSEIF mouseCol >= __APP_RIGHT_CTRL_COL + 2 _ANDALSO mouseCol <= __APP_RIGHT_CTRL_COL + 2 + __APP_VALUE_W - 1 THEN
                outPart = __APP_PART_VALUE
            ELSEIF mouseCol >= __APP_RIGHT_CTRL_COL + 2 + __APP_VALUE_W _ANDALSO mouseCol <= __APP_RIGHT_CTRL_COL + 4 + __APP_VALUE_W THEN
                outPart = __APP_PART_RIGHT
            ELSE
                outPart = __APP_PART_ROW
            END IF
            EXIT SUB
        END IF
    END IF

    ' Action buttons (14..17)
    IF mouseRow = __APP_BTN_ROW THEN
        IF mouseCol >= __APP_BTN_OPEN_COL _ANDALSO mouseCol < __APP_BTN_OPEN_COL + LEN(__APP_BTN_OPEN_CAPTION) THEN
            outItem = __APP_ITEM_BTN_OPEN: outPart = __APP_PART_VALUE
        ELSEIF mouseCol >= __APP_BTN_RESET_COL _ANDALSO mouseCol < __APP_BTN_RESET_COL + LEN(__APP_BTN_RESET_CAPTION) THEN
            outItem = __APP_ITEM_BTN_RESET: outPart = __APP_PART_VALUE
        ELSEIF mouseCol >= __APP_BTN_HELP_COL _ANDALSO mouseCol < __APP_BTN_HELP_COL + LEN(__APP_BTN_HELP_CAPTION) THEN
            outItem = __APP_ITEM_BTN_HELP: outPart = __APP_PART_VALUE
        ELSEIF mouseCol >= __APP_BTN_QUIT_COL _ANDALSO mouseCol < __APP_BTN_QUIT_COL + LEN(__APP_BTN_QUIT_CAPTION) THEN
            outItem = __APP_ITEM_BTN_QUIT: outPart = __APP_PART_VALUE
        END IF
        EXIT SUB
    END IF

    ' Drop zone (clickable shortcut for Open File(s))
    IF mouseRow >= __APP_DROP_ROW _ANDALSO mouseRow <= __APP_DROP_ROW + __APP_DROP_H - 1 THEN
        IF mouseCol >= __APP_DROP_COL _ANDALSO mouseCol <= __APP_DROP_COL + __APP_DROP_W - 1 THEN
            outItem = __APP_ITEM_DROPZONE: outPart = __APP_PART_VALUE
        END IF
    END IF
END SUB

''' @brief Draws a single setting row with label, hover/pressed stepper arrows, and styled value cell.
''' @param itemIdx Setting item ID (1..12).
''' @param label Text label.
''' @param labelCol 1-based column for the label.
''' @param ctrlCol 1-based column for the left stepper arrow.
''' @param rowIdx 1-based row on the menu screen.
''' @param rowW Total highlight bar width spanning label and control.
''' @param isFocused _TRUE when focused.
''' @param hoverPart Hovered part (__APP_PART_*) for this row, or __APP_PART_NONE.
''' @param pressedPart Pressed part (__APP_PART_*) while mouse is held inside this row, or __APP_PART_NONE.
''' @param isEditing _TRUE when editing inline.
''' @param editBuf Current inline edit digits.
''' @param editCursorOn _TRUE when the edit cursor is visible.
SUB __App_TuiDrawSettingRow (itemIdx AS LONG, label AS STRING, labelCol AS LONG, ctrlCol AS LONG, rowIdx AS LONG, rowW AS LONG, isFocused AS _BYTE, hoverPart AS _UNSIGNED _BYTE, pressedPart AS _UNSIGNED _BYTE, isEditing AS _BYTE, editBuf AS STRING, editCursorOn AS _BYTE)
    DIM rowBg AS _UNSIGNED LONG, labelFg AS _UNSIGNED LONG
    DIM leftFg AS _UNSIGNED LONG, leftBg AS _UNSIGNED LONG
    DIM rightFg AS _UNSIGNED LONG, rightBg AS _UNSIGNED LONG

    IF isFocused THEN
        rowBg = __APP_COL_CYAN
        labelFg = __APP_COL_YELLOW
        leftFg = __APP_COL_YELLOW
        rightFg = __APP_COL_YELLOW
    ELSE
        rowBg = __APP_COL_BLUE
        labelFg = __APP_COL_GRAY
        leftFg = __APP_COL_LTCYAN
        rightFg = __APP_COL_LTCYAN
    END IF

    leftBg = rowBg
    rightBg = rowBg

    IF pressedPart = __APP_PART_LEFT THEN
        leftFg = __APP_COL_YELLOW
        leftBg = __APP_COL_BLACK
    ELSEIF hoverPart = __APP_PART_LEFT THEN
        leftFg = __APP_COL_BLACK
        leftBg = __APP_COL_LTCYAN
    END IF

    IF pressedPart = __APP_PART_RIGHT THEN
        rightFg = __APP_COL_YELLOW
        rightBg = __APP_COL_BLACK
    ELSEIF hoverPart = __APP_PART_RIGHT THEN
        rightFg = __APP_COL_BLACK
        rightBg = __APP_COL_LTCYAN
    END IF

    __App_TuiFillRect labelCol - 1, rowIdx, rowW, 1, _ASC_SPACE, labelFg, rowBg
    __App_TuiText labelCol, rowIdx, label, labelFg, rowBg
    __App_TuiText ctrlCol - 1, rowIdx, " " + CHR$(17) + " ", leftFg, leftBg

    DIM valText AS STRING: valText = __App_TuiFormatValue(itemIdx, editBuf, isEditing, editCursorOn)
    DIM valFg AS _UNSIGNED LONG, valBg AS _UNSIGNED LONG

    IF isEditing THEN
        valFg = __APP_COL_LTCYAN
        valBg = __APP_COL_BLACK
    ELSEIF pressedPart = __APP_PART_VALUE THEN
        valBg = __APP_COL_BLACK
        IF __App_TuiIsBoolItem(itemIdx) THEN
            IF INSTR(valText, "ON") > 0 THEN valFg = __APP_COL_LTGREEN ELSE valFg = __APP_COL_LTRED
        ELSE
            valFg = __APP_COL_YELLOW
        END IF
    ELSE
        IF hoverPart = __APP_PART_VALUE THEN
            valBg = __APP_COL_HOVERBLUE
        ELSE
            valBg = rowBg
        END IF

        IF __App_TuiIsBoolItem(itemIdx) THEN
            IF INSTR(valText, "ON") > 0 THEN
                valFg = __APP_COL_LTGREEN
            ELSE
                valFg = __APP_COL_LTRED
            END IF
        ELSE
            valFg = __APP_COL_WHITE
        END IF
    END IF

    __App_TuiText ctrlCol + 2, rowIdx, valText, valFg, valBg
    __App_TuiText ctrlCol + 2 + __APP_VALUE_W, rowIdx, " " + CHR$(16) + " ", rightFg, rightBg
END SUB

''' @brief Draws the centered modal help overlay listing menu and viewer controls.
SUB __App_TuiDrawHelpModal ()
    __App_TuiBox 9, 4, 62, 18, "Keyboard & Mouse Controls", _TRUE, __APP_COL_LTCYAN, __APP_COL_BLUE, _TRUE

    __App_TuiText 11, 6, "MAIN MENU", __APP_COL_YELLOW, __APP_COL_BLUE
    __App_TuiText 11, 7, "  Arrows / Tab / Mouse    Navigate & click controls", __APP_COL_WHITE, __APP_COL_BLUE
    __App_TuiText 11, 8, "  Left/Right / Wheel      Step/cycle (Shift: x10/x100)", __APP_COL_WHITE, __APP_COL_BLUE
    __App_TuiText 11, 9, "  0-9 / Enter / BkSp      Edit Width, Height, or Speed", __APP_COL_WHITE, __APP_COL_BLUE
    __App_TuiText 11, 10, "  F1 / O   Open files     B  Baud preset    M  Music", __APP_COL_WHITE, __APP_COL_BLUE
    __App_TuiText 11, 11, "  R        Reset defaults H/? Help          Esc Quit", __APP_COL_WHITE, __APP_COL_BLUE

    __App_TuiText 11, 13, "VIEWER", __APP_COL_YELLOW, __APP_COL_BLUE
    __App_TuiText 11, 14, "  Space    Pause/resume   B  Baud preset    M  Music", __APP_COL_WHITE, __APP_COL_BLUE
    __App_TuiText 11, 15, "  + / -    Speed +/-10    Alt+Enter         Fullscreen", __APP_COL_WHITE, __APP_COL_BLUE
    __App_TuiText 11, 16, "  Arrows / PgUp / PgDn    Pan viewport & scrollback", __APP_COL_WHITE, __APP_COL_BLUE
    __App_TuiText 11, 17, "  Home / Ctrl+Home / End  Top / Oldest / Follow bottom", __APP_COL_WHITE, __APP_COL_BLUE
    __App_TuiText 11, 18, "  Shift+Del Delete file   Esc Return to main menu", __APP_COL_WHITE, __APP_COL_BLUE

    __App_TuiText 24, 20, "Press any key or click to close", __APP_COL_LTCYAN, __APP_COL_BLUE
END SUB

''' @brief Draws the highlighted bottom key-shortcut bar.
SUB __App_TuiDrawStatusBar ()
    __App_TuiFillRect 1, __APP_MENU_ROWS, __APP_MENU_COLS, 1, _ASC_SPACE, __APP_COL_BLACK, __APP_COL_GRAY

    DIM col AS LONG: col = 2
    __App_TuiText col, __APP_MENU_ROWS, "F1", __APP_COL_RED, __APP_COL_GRAY: col = col + 2
    __App_TuiText col, __APP_MENU_ROWS, " Open  ", __APP_COL_BLACK, __APP_COL_GRAY: col = col + 7
    __App_TuiText col, __APP_MENU_ROWS, "Tab", __APP_COL_RED, __APP_COL_GRAY: col = col + 3
    __App_TuiText col, __APP_MENU_ROWS, " Next  ", __APP_COL_BLACK, __APP_COL_GRAY: col = col + 7
    __App_TuiText col, __APP_MENU_ROWS, CHR$(17) + "/" + CHR$(16), __APP_COL_RED, __APP_COL_GRAY: col = col + 3
    __App_TuiText col, __APP_MENU_ROWS, " Adjust  ", __APP_COL_BLACK, __APP_COL_GRAY: col = col + 9
    __App_TuiText col, __APP_MENU_ROWS, "Enter", __APP_COL_RED, __APP_COL_GRAY: col = col + 5
    __App_TuiText col, __APP_MENU_ROWS, " Edit  ", __APP_COL_BLACK, __APP_COL_GRAY: col = col + 7
    __App_TuiText col, __APP_MENU_ROWS, "B", __APP_COL_RED, __APP_COL_GRAY: col = col + 1
    __App_TuiText col, __APP_MENU_ROWS, " Baud  ", __APP_COL_BLACK, __APP_COL_GRAY: col = col + 7
    __App_TuiText col, __APP_MENU_ROWS, "M", __APP_COL_RED, __APP_COL_GRAY: col = col + 1
    __App_TuiText col, __APP_MENU_ROWS, " Music  ", __APP_COL_BLACK, __APP_COL_GRAY: col = col + 8
    __App_TuiText col, __APP_MENU_ROWS, "H", __APP_COL_RED, __APP_COL_GRAY: col = col + 1
    __App_TuiText col, __APP_MENU_ROWS, " Help  ", __APP_COL_BLACK, __APP_COL_GRAY: col = col + 7
    __App_TuiText col, __APP_MENU_ROWS, "Esc", __APP_COL_RED, __APP_COL_GRAY: col = col + 3
    __App_TuiText col, __APP_MENU_ROWS, " Quit", __APP_COL_BLACK, __APP_COL_GRAY
END SUB

''' @brief Returns hoverPart if itemIdx matches hoverItem, otherwise __APP_PART_NONE.
''' @param itemIdx Target item ID.
''' @param hoverItem Hovered item ID.
''' @param hoverPart Hovered part.
''' @return Matching part or __APP_PART_NONE.
FUNCTION __App_TuiPartForItem (itemIdx AS LONG, hoverItem AS LONG, hoverPart AS _UNSIGNED _BYTE) AS _UNSIGNED _BYTE
    IF itemIdx = hoverItem THEN
        __App_TuiPartForItem = hoverPart
    ELSE
        __App_TuiPartForItem = __APP_PART_NONE
    END IF
END FUNCTION

''' @brief Renders the entire 80x25 classic DOS/BBS main menu screen.
''' @param focusItem Currently focused item ID (1..16).
''' @param hoverItem Currently hovered item ID (0 if none).
''' @param hoverPart Currently hovered part (__APP_PART_*).
''' @param pressedItem Item ID showing pressed-down feedback (0 if none).
''' @param pressedPart Part showing pressed-down feedback (__APP_PART_*).
''' @param isEditing _TRUE while inline numeric editing is active.
''' @param editBuf Current inline edit digits.
''' @param editCursorOn _TRUE on visible edit cursor phase.
''' @param showHelp _TRUE to draw the help modal overlay.
SUB __App_TuiRenderMenu (focusItem AS LONG, hoverItem AS LONG, hoverPart AS _UNSIGNED _BYTE, pressedItem AS LONG, pressedPart AS _UNSIGNED _BYTE, isEditing AS _BYTE, editBuf AS STRING, editCursorOn AS _BYTE, showHelp AS _BYTE)
    SHARED __App_State AS __App_StateData

    ' Desktop fill
    __App_TuiFillRect 1, 1, __APP_MENU_COLS, __APP_MENU_ROWS, _ASC_SPACE, __APP_COL_GRAY, __APP_COL_BLUE

    ' Left and right option panels
    __App_TuiBox __APP_LEFT_BOX_COL, __APP_PANEL_TOP_ROW, __APP_LEFT_BOX_W, __APP_PANEL_H, "Display & Cursor", _TRUE, __APP_COL_LTCYAN, __APP_COL_BLUE, _TRUE
    __App_TuiBox __APP_RIGHT_BOX_COL, __APP_PANEL_TOP_ROW, __APP_RIGHT_BOX_W, __APP_PANEL_H, "Playback & Emulation", _TRUE, __APP_COL_LTCYAN, __APP_COL_BLUE, _TRUE

    ' Left panel rows (1..6)
    __App_TuiDrawSettingRow __APP_ITEM_WIDTH, "Canvas Width", __APP_LEFT_LABEL_COL, __APP_LEFT_CTRL_COL, __APP_FIRST_ITEM_ROW, 35, focusItem = __APP_ITEM_WIDTH, __App_TuiPartForItem(__APP_ITEM_WIDTH, hoverItem, hoverPart), __App_TuiPartForItem(__APP_ITEM_WIDTH, pressedItem, pressedPart), isEditing _ANDALSO focusItem = __APP_ITEM_WIDTH, editBuf, editCursorOn
    __App_TuiDrawSettingRow __APP_ITEM_HEIGHT, "Canvas Height", __APP_LEFT_LABEL_COL, __APP_LEFT_CTRL_COL, __APP_FIRST_ITEM_ROW + 1, 35, focusItem = __APP_ITEM_HEIGHT, __App_TuiPartForItem(__APP_ITEM_HEIGHT, hoverItem, hoverPart), __App_TuiPartForItem(__APP_ITEM_HEIGHT, pressedItem, pressedPart), isEditing _ANDALSO focusItem = __APP_ITEM_HEIGHT, editBuf, editCursorOn
    __App_TuiDrawSettingRow __APP_ITEM_FONT, "Font Height", __APP_LEFT_LABEL_COL, __APP_LEFT_CTRL_COL, __APP_FIRST_ITEM_ROW + 2, 35, focusItem = __APP_ITEM_FONT, __App_TuiPartForItem(__APP_ITEM_FONT, hoverItem, hoverPart), __App_TuiPartForItem(__APP_ITEM_FONT, pressedItem, pressedPart), _FALSE, editBuf, _FALSE
    __App_TuiDrawSettingRow __APP_ITEM_RENDER, "Render Mode", __APP_LEFT_LABEL_COL, __APP_LEFT_CTRL_COL, __APP_FIRST_ITEM_ROW + 3, 35, focusItem = __APP_ITEM_RENDER, __App_TuiPartForItem(__APP_ITEM_RENDER, hoverItem, hoverPart), __App_TuiPartForItem(__APP_ITEM_RENDER, pressedItem, pressedPart), _FALSE, editBuf, _FALSE
    __App_TuiDrawSettingRow __APP_ITEM_CURSOR, "Stream Cursor", __APP_LEFT_LABEL_COL, __APP_LEFT_CTRL_COL, __APP_FIRST_ITEM_ROW + 4, 35, focusItem = __APP_ITEM_CURSOR, __App_TuiPartForItem(__APP_ITEM_CURSOR, hoverItem, hoverPart), __App_TuiPartForItem(__APP_ITEM_CURSOR, pressedItem, pressedPart), _FALSE, editBuf, _FALSE
    __App_TuiDrawSettingRow __APP_ITEM_CURBLINK, "Cursor Blink", __APP_LEFT_LABEL_COL, __APP_LEFT_CTRL_COL, __APP_FIRST_ITEM_ROW + 5, 35, focusItem = __APP_ITEM_CURBLINK, __App_TuiPartForItem(__APP_ITEM_CURBLINK, hoverItem, hoverPart), __App_TuiPartForItem(__APP_ITEM_CURBLINK, pressedItem, pressedPart), _FALSE, editBuf, _FALSE

    ' Right panel rows (7..13)
    __App_TuiDrawSettingRow __APP_ITEM_SPEED, "Speed (B/s)", __APP_RIGHT_LABEL_COL, __APP_RIGHT_CTRL_COL, __APP_FIRST_ITEM_ROW, 34, focusItem = __APP_ITEM_SPEED, __App_TuiPartForItem(__APP_ITEM_SPEED, hoverItem, hoverPart), __App_TuiPartForItem(__APP_ITEM_SPEED, pressedItem, pressedPart), isEditing _ANDALSO focusItem = __APP_ITEM_SPEED, editBuf, editCursorOn
    __App_TuiDrawSettingRow __APP_ITEM_MUSIC, "ANSI Music", __APP_RIGHT_LABEL_COL, __APP_RIGHT_CTRL_COL, __APP_FIRST_ITEM_ROW + 1, 34, focusItem = __APP_ITEM_MUSIC, __App_TuiPartForItem(__APP_ITEM_MUSIC, hoverItem, hoverPart), __App_TuiPartForItem(__APP_ITEM_MUSIC, pressedItem, pressedPart), _FALSE, editBuf, _FALSE
    __App_TuiDrawSettingRow __APP_ITEM_SAUCE, "Use SAUCE", __APP_RIGHT_LABEL_COL, __APP_RIGHT_CTRL_COL, __APP_FIRST_ITEM_ROW + 2, 34, focusItem = __APP_ITEM_SAUCE, __App_TuiPartForItem(__APP_ITEM_SAUCE, hoverItem, hoverPart), __App_TuiPartForItem(__APP_ITEM_SAUCE, pressedItem, pressedPart), _FALSE, editBuf, _FALSE
    __App_TuiDrawSettingRow __APP_ITEM_ICE, "iCE Colors", __APP_RIGHT_LABEL_COL, __APP_RIGHT_CTRL_COL, __APP_FIRST_ITEM_ROW + 3, 34, focusItem = __APP_ITEM_ICE, __App_TuiPartForItem(__APP_ITEM_ICE, hoverItem, hoverPart), __App_TuiPartForItem(__APP_ITEM_ICE, pressedItem, pressedPart), _FALSE, editBuf, _FALSE
    __App_TuiDrawSettingRow __APP_ITEM_SCROLLBACK, "Scrollback", __APP_RIGHT_LABEL_COL, __APP_RIGHT_CTRL_COL, __APP_FIRST_ITEM_ROW + 4, 34, focusItem = __APP_ITEM_SCROLLBACK, __App_TuiPartForItem(__APP_ITEM_SCROLLBACK, hoverItem, hoverPart), __App_TuiPartForItem(__APP_ITEM_SCROLLBACK, pressedItem, pressedPart), _FALSE, editBuf, _FALSE
    __App_TuiDrawSettingRow __APP_ITEM_AUTOWRAP, "Auto-Wrap", __APP_RIGHT_LABEL_COL, __APP_RIGHT_CTRL_COL, __APP_FIRST_ITEM_ROW + 5, 34, focusItem = __APP_ITEM_AUTOWRAP, __App_TuiPartForItem(__APP_ITEM_AUTOWRAP, hoverItem, hoverPart), __App_TuiPartForItem(__APP_ITEM_AUTOWRAP, pressedItem, pressedPart), _FALSE, editBuf, _FALSE
    __App_TuiDrawSettingRow __APP_ITEM_SCROLL, "Scrolling", __APP_RIGHT_LABEL_COL, __APP_RIGHT_CTRL_COL, __APP_FIRST_ITEM_ROW + 6, 34, focusItem = __APP_ITEM_SCROLL, __App_TuiPartForItem(__APP_ITEM_SCROLL, hoverItem, hoverPart), __App_TuiPartForItem(__APP_ITEM_SCROLL, pressedItem, pressedPart), _FALSE, editBuf, _FALSE

    ' Files & active profile box (interactive drop zone with hover & pressed states)
    DIM dropBorder AS _UNSIGNED LONG: dropBorder = __APP_COL_LTCYAN
    DIM dropFill AS _UNSIGNED LONG: dropFill = __APP_COL_BLUE
    DIM dropShadow AS _BYTE: dropShadow = _TRUE
    IF pressedItem = __APP_ITEM_DROPZONE THEN
        dropBorder = __APP_COL_WHITE
        dropFill = __APP_COL_HOVERBLUE
        dropShadow = _FALSE
    ELSEIF hoverItem = __APP_ITEM_DROPZONE THEN
        dropBorder = __APP_COL_YELLOW
    END IF

    __App_TuiBox __APP_DROP_COL, __APP_DROP_ROW, __APP_DROP_W, __APP_DROP_H, "Files & Active Profile", _TRUE, dropBorder, dropFill, dropShadow
    __App_TuiText 5, __APP_DROP_ROW + 1, "Drag & drop .ANS/.ASC/.DIZ/.NFO/.TXT files here, or click Open below.", __APP_COL_WHITE, dropFill

    DIM spdLabel AS STRING
    IF __App_State.ansiCps <= 0 THEN spdLabel = "MAX" ELSE spdLabel = _TOSTR$(__App_State.ansiCps) + " B/s"
    DIM modeShort AS STRING
    IF __App_State.renderMode = __APP_RENDER_TEXT0 THEN modeShort = "TEXT0" ELSE modeShort = "32bpp"
    DIM sauceLabel AS STRING: IF __App_State.useSauce THEN sauceLabel = "ON" ELSE sauceLabel = "OFF"
    DIM iceLabel AS STRING: IF __App_State.iceColors THEN iceLabel = "ON" ELSE iceLabel = "OFF"
    DIM scrLabel AS STRING: IF __App_State.scrollEnabled THEN scrLabel = "ON" ELSE scrLabel = "OFF"
    DIM summary AS STRING
    summary = _TOSTR$(__App_State.canvasCols) + "x" + _TOSTR$(__App_State.canvasRows) + " " + _
        _TOSTR$(__App_State.canvasFontSize) + "px " + modeShort + _
        " | " + spdLabel + " | Music:" + __App_MusicLabel + " | SAUCE:" + sauceLabel + " | iCE:" + iceLabel + " | Scr:" + scrLabel
    __App_TuiText 5, __APP_DROP_ROW + 2, LEFT$(summary, 71), __APP_COL_YELLOW, dropFill

    ' Action buttons
    __App_TuiButton __APP_BTN_OPEN_COL, __APP_BTN_ROW, __APP_BTN_OPEN_CAPTION, focusItem = __APP_ITEM_BTN_OPEN, hoverItem = __APP_ITEM_BTN_OPEN, pressedItem = __APP_ITEM_BTN_OPEN
    __App_TuiButton __APP_BTN_RESET_COL, __APP_BTN_ROW, __APP_BTN_RESET_CAPTION, focusItem = __APP_ITEM_BTN_RESET, hoverItem = __APP_ITEM_BTN_RESET, pressedItem = __APP_ITEM_BTN_RESET
    __App_TuiButton __APP_BTN_HELP_COL, __APP_BTN_ROW, __APP_BTN_HELP_CAPTION, focusItem = __APP_ITEM_BTN_HELP, hoverItem = __APP_ITEM_BTN_HELP, pressedItem = __APP_ITEM_BTN_HELP
    __App_TuiButton __APP_BTN_QUIT_COL, __APP_BTN_ROW, __APP_BTN_QUIT_CAPTION, focusItem = __APP_ITEM_BTN_QUIT, hoverItem = __APP_ITEM_BTN_QUIT, pressedItem = __APP_ITEM_BTN_QUIT

    ' Context hint box
    __App_TuiBox 3, 21, 75, 3, "Hint", _FALSE, __APP_COL_GRAY, __APP_COL_BLUE, _FALSE
    __App_TuiText 5, 22, LEFT$(__App_TuiHintForItem(focusItem, isEditing), 71), __APP_COL_WHITE, __APP_COL_BLUE

    ' Status bar
    __App_TuiDrawStatusBar

    IF showHelp THEN __App_TuiDrawHelpModal
END SUB

''' @brief Displays the interactive 80x25 classic DOS/BBS main menu and returns the chosen action.
''' @return The next application event code (__APP_EVENT_*).
FUNCTION __App_RunWelcomeScreen () AS _BYTE
    SHARED __App_State AS __App_StateData

    DIM oldCanvas AS LONG: oldCanvas = __App_State.canvasImage
    DIM menuImage AS LONG: menuImage = _NEWIMAGE(__APP_MENU_COLS * __APP_CELL_WIDTH, __APP_MENU_ROWS * __APP_CANVAS_FONT_DEFAULT, 32)
    __App_State.canvasImage = menuImage
    SCREEN __App_State.canvasImage
    _FONT __APP_CANVAS_FONT_DEFAULT
    _PRINTMODE _KEEPBACKGROUND
    _TITLE __App_FormatWelcomeTitle
    IF oldCanvas < _INVALID_IMAGE _ANDALSO oldCanvas <> __App_State.canvasImage THEN
        _FREEIMAGE oldCanvas
    END IF

    DIM focusItem AS LONG: focusItem = __APP_ITEM_BTN_OPEN
    DIM isEditing AS _BYTE: isEditing = _FALSE
    DIM editBuf AS STRING: editBuf = _STR_EMPTY
    DIM editCursorOn AS _BYTE: editCursorOn = _TRUE
    DIM lastBlinkTick AS _UNSIGNED _INTEGER64: lastBlinkTick = Time_GetMilliseconds
    DIM showHelp AS _BYTE: showHelp = _FALSE
    DIM helpPressActive AS _BYTE: helpPressActive = _FALSE
    DIM dirty AS _BYTE: dirty = _TRUE
    DIM nextEvent AS _BYTE: nextEvent = __APP_EVENT_NONE

    ' Clear any stale mouse state left from the viewer
    DO WHILE _MOUSEINPUT
    LOOP

    DIM prevMouseCol AS LONG: prevMouseCol = -1
    DIM prevMouseRow AS LONG: prevMouseRow = -1
    DIM prevMouseDown AS _BYTE: prevMouseDown = _FALSE
    DIM mouseCol AS LONG, mouseRow AS LONG, mouseWheel AS LONG
    DIM downEvent AS _BYTE, downCol AS LONG, downRow AS LONG
    DIM upEvent AS _BYTE, upCol AS LONG, upRow AS LONG
    DIM pressActive AS _BYTE: pressActive = _FALSE
    DIM pressItem AS LONG: pressItem = 0
    DIM pressPart AS _UNSIGNED _BYTE: pressPart = __APP_PART_NONE
    DIM hoverItem AS LONG: hoverItem = 0
    DIM hoverPart AS _UNSIGNED _BYTE: hoverPart = __APP_PART_NONE
    DIM shownPressItem AS LONG: shownPressItem = 0
    DIM shownPressPart AS _UNSIGNED _BYTE: shownPressPart = __APP_PART_NONE
    DIM prevHoverItem AS LONG: prevHoverItem = -1
    DIM prevHoverPart AS _UNSIGNED _BYTE: prevHoverPart = __APP_PART_NONE
    DIM hitItem AS LONG, hitPart AS _UNSIGNED _BYTE

    DO
        IF _TOTALDROPPEDFILES > 0 THEN
            nextEvent = __APP_EVENT_DROP
            EXIT DO
        END IF

        mouseWheel = 0
        downEvent = _FALSE
        upEvent = _FALSE
        DO WHILE _MOUSEINPUT
            mouseCol = (_MOUSEX \ __APP_CELL_WIDTH) + 1
            mouseRow = (_MOUSEY \ __APP_CANVAS_FONT_DEFAULT) + 1
            DIM btnNow AS _BYTE: btnNow = _MOUSEBUTTON(1)
            IF btnNow _ANDALSO (NOT prevMouseDown) THEN
                downEvent = _TRUE
                downCol = mouseCol
                downRow = mouseRow
            ELSEIF (NOT btnNow) _ANDALSO prevMouseDown THEN
                upEvent = _TRUE
                upCol = mouseCol
                upRow = mouseRow
            END IF
            prevMouseDown = btnNow
            mouseWheel = mouseWheel + _MOUSEWHEEL
        LOOP

        DIM keyCode AS LONG: keyCode = _KEYHIT
        DIM shiftDown AS _BYTE: shiftDown = (_KEYDOWN(__APP_KEY_LSHIFT) _ORELSE _KEYDOWN(__APP_KEY_RSHIFT))

        ' Help modal dismisses cleanly on keypress or complete click (down + up while Help is open)
        IF showHelp THEN
            IF keyCode > 0 THEN
                showHelp = _FALSE
                helpPressActive = _FALSE
                dirty = _TRUE
            ELSEIF downEvent THEN
                helpPressActive = _TRUE
            ELSEIF upEvent _ANDALSO helpPressActive THEN
                showHelp = _FALSE
                helpPressActive = _FALSE
                dirty = _TRUE
            END IF
        ELSE
            ' Mouse down captures the active hitbox without firing yet
            IF downEvent THEN
                __App_TuiHitTest downCol, downRow, hitItem, hitPart
                IF isEditing _ANDALSO (hitItem <> focusItem _ORELSE hitPart <> __APP_PART_VALUE) THEN
                    __App_TuiCommitEdit focusItem, editBuf
                    isEditing = _FALSE
                    dirty = _TRUE
                END IF

                IF hitItem >= 1 THEN
                    pressActive = _TRUE
                    pressItem = hitItem
                    pressPart = hitPart
                    IF hitItem <= __APP_ITEM_FOCUS_COUNT THEN focusItem = hitItem
                ELSE
                    pressActive = _FALSE
                    pressItem = 0
                    pressPart = __APP_PART_NONE
                END IF
                dirty = _TRUE
            END IF

            ' Track hover and pressed-inside feedback while moving or holding
            IF mouseCol <> prevMouseCol _ORELSE mouseRow <> prevMouseRow _ORELSE downEvent _ORELSE upEvent THEN
                prevMouseCol = mouseCol
                prevMouseRow = mouseRow
                __App_TuiHitTest mouseCol, mouseRow, hitItem, hitPart

                IF pressActive THEN
                    ' While captured, only show pressed state if pointer stays inside the captured hitbox
                    hoverItem = 0
                    hoverPart = __APP_PART_NONE
                    IF hitItem = pressItem _ANDALSO hitPart = pressPart THEN
                        shownPressItem = pressItem
                        shownPressPart = pressPart
                    ELSE
                        shownPressItem = 0
                        shownPressPart = __APP_PART_NONE
                    END IF
                    dirty = _TRUE
                ELSE
                    hoverItem = hitItem
                    hoverPart = hitPart
                    shownPressItem = 0
                    shownPressPart = __APP_PART_NONE
                    IF hoverItem <> prevHoverItem _ORELSE hoverPart <> prevHoverPart THEN
                        prevHoverItem = hoverItem
                        prevHoverPart = hoverPart
                        IF hoverItem >= 1 _ANDALSO hoverItem <= __APP_ITEM_FOCUS_COUNT _ANDALSO (NOT isEditing) THEN
                            focusItem = hoverItem
                        END IF
                        dirty = _TRUE
                    END IF
                END IF
            END IF

            ' Mouse up triggers action only when released inside the exact same hitbox as mouse down
            IF upEvent THEN
                IF pressActive THEN
                    __App_TuiHitTest upCol, upRow, hitItem, hitPart
                    IF hitItem = pressItem _ANDALSO hitPart = pressPart THEN
                        SELECT CASE pressItem
                            CASE __APP_ITEM_WIDTH TO __APP_ITEM_SCROLL
                                focusItem = pressItem
                                IF pressPart = __APP_PART_LEFT THEN
                                    __App_TuiStepItem pressItem, -1, shiftDown
                                ELSEIF pressPart = __APP_PART_RIGHT THEN
                                    __App_TuiStepItem pressItem, 1, shiftDown
                                ELSEIF pressPart = __APP_PART_VALUE THEN
                                    IF __App_TuiIsNumericItem(pressItem) THEN
                                        isEditing = _TRUE
                                        SELECT CASE pressItem
                                            CASE __APP_ITEM_WIDTH: editBuf = _TOSTR$(__App_State.canvasCols)
                                            CASE __APP_ITEM_HEIGHT: editBuf = _TOSTR$(__App_State.canvasRows)
                                            CASE __APP_ITEM_SPEED: editBuf = _TOSTR$(__App_State.ansiCps)
                                        END SELECT
                                        editCursorOn = _TRUE
                                        lastBlinkTick = Time_GetMilliseconds
                                    ELSE
                                        __App_TuiStepItem pressItem, 1, _FALSE
                                    END IF
                                END IF

                            CASE __APP_ITEM_BTN_OPEN, __APP_ITEM_DROPZONE
                                nextEvent = __APP_EVENT_LOAD

                            CASE __APP_ITEM_BTN_RESET
                                focusItem = __APP_ITEM_BTN_RESET
                                __App_ResetDefaults

                            CASE __APP_ITEM_BTN_HELP
                                focusItem = __APP_ITEM_BTN_HELP
                                showHelp = _TRUE
                                helpPressActive = _FALSE

                            CASE __APP_ITEM_BTN_QUIT
                                nextEvent = __APP_EVENT_QUIT
                        END SELECT
                    END IF
                END IF

                pressActive = _FALSE
                pressItem = 0
                pressPart = __APP_PART_NONE
                shownPressItem = 0
                shownPressPart = __APP_PART_NONE
                __App_TuiHitTest upCol, upRow, hoverItem, hoverPart
                prevHoverItem = hoverItem
                prevHoverPart = hoverPart
                dirty = _TRUE
            END IF

            ' Mouse wheel steps/cycles hovered or focused setting item
            IF mouseWheel <> 0 _ANDALSO (NOT pressActive) THEN
                __App_TuiHitTest mouseCol, mouseRow, hitItem, hitPart
                DIM wheelTarget AS LONG: wheelTarget = hitItem
                IF wheelTarget < __APP_ITEM_WIDTH _ORELSE wheelTarget > __APP_ITEM_SCROLL THEN wheelTarget = focusItem
                IF wheelTarget >= __APP_ITEM_WIDTH _ANDALSO wheelTarget <= __APP_ITEM_SCROLL THEN
                    IF isEditing THEN
                        __App_TuiCommitEdit focusItem, editBuf
                        isEditing = _FALSE
                    END IF
                    focusItem = wheelTarget
                    IF mouseWheel < 0 THEN
                        __App_TuiStepItem wheelTarget, 1, shiftDown
                    ELSE
                        __App_TuiStepItem wheelTarget, -1, shiftDown
                    END IF
                    dirty = _TRUE
                END IF
            END IF

            ' Keyboard dispatch
            IF keyCode > 0 THEN
                IF isEditing THEN
                    SELECT CASE keyCode
                        CASE ASC_0 TO ASC_9
                            IF LEN(editBuf) < __App_TuiMaxDigits(focusItem) THEN
                                editBuf = editBuf + CHR$(keyCode)
                                dirty = _TRUE
                            END IF

                        CASE __APP_KEY_BS
                            IF LEN(editBuf) > 0 THEN
                                editBuf = LEFT$(editBuf, LEN(editBuf) - 1)
                                dirty = _TRUE
                            END IF

                        CASE __APP_KEY_ENTER
                            __App_TuiCommitEdit focusItem, editBuf
                            isEditing = _FALSE
                            dirty = _TRUE

                        CASE _KEY_ESC
                            isEditing = _FALSE
                            dirty = _TRUE

                        CASE _KEY_UP, _KEY_DOWN, _KEY_TAB, _KEY_LEFT, _KEY_RIGHT
                            __App_TuiCommitEdit focusItem, editBuf
                            isEditing = _FALSE
                            dirty = _TRUE
                    END SELECT
                ELSE
                    SELECT CASE keyCode
                        CASE _KEY_ESC
                            nextEvent = __APP_EVENT_QUIT

                        CASE _KEY_F1, __APP_KEY_UPPER_O, __APP_KEY_LOWER_O
                            nextEvent = __APP_EVENT_LOAD

                        CASE __APP_KEY_UPPER_B, __APP_KEY_LOWER_B
                            __App_State.ansiCps = __App_NextBaudPreset(__App_State.ansiCps)
                            dirty = _TRUE

                        CASE __APP_KEY_UPPER_M, __APP_KEY_LOWER_M
                            __App_State.musicEnabled = NOT __App_State.musicEnabled
                            dirty = _TRUE

                        CASE __APP_KEY_UPPER_R, __APP_KEY_LOWER_R
                            __App_ResetDefaults
                            dirty = _TRUE

                        CASE __APP_KEY_UPPER_H, __APP_KEY_LOWER_H, __APP_KEY_QUESTION
                            showHelp = _TRUE
                            helpPressActive = _FALSE
                            dirty = _TRUE

                        CASE __APP_KEY_TAB
                            IF shiftDown THEN
                                focusItem = focusItem - 1
                                IF focusItem < 1 THEN focusItem = __APP_ITEM_FOCUS_COUNT
                            ELSE
                                focusItem = focusItem + 1
                                IF focusItem > __APP_ITEM_FOCUS_COUNT THEN focusItem = 1
                            END IF
                            dirty = _TRUE

                        CASE _KEY_UP
                            IF focusItem >= __APP_ITEM_BTN_OPEN THEN
                                IF focusItem <= __APP_ITEM_BTN_RESET THEN focusItem = __APP_ITEM_CURBLINK ELSE focusItem = __APP_ITEM_SCROLL
                            ELSEIF focusItem = __APP_ITEM_WIDTH THEN
                                focusItem = __APP_ITEM_BTN_OPEN
                            ELSEIF focusItem = __APP_ITEM_SPEED THEN
                                focusItem = __APP_ITEM_BTN_HELP
                            ELSE
                                focusItem = focusItem - 1
                            END IF
                            dirty = _TRUE

                        CASE _KEY_DOWN
                            IF focusItem = __APP_ITEM_CURBLINK THEN
                                focusItem = __APP_ITEM_BTN_OPEN
                            ELSEIF focusItem = __APP_ITEM_SCROLL THEN
                                focusItem = __APP_ITEM_BTN_HELP
                            ELSEIF focusItem >= __APP_ITEM_BTN_OPEN THEN
                                IF focusItem <= __APP_ITEM_BTN_RESET THEN focusItem = __APP_ITEM_WIDTH ELSE focusItem = __APP_ITEM_SPEED
                            ELSE
                                focusItem = focusItem + 1
                            END IF
                            dirty = _TRUE

                        CASE _KEY_LEFT
                            IF focusItem >= __APP_ITEM_WIDTH _ANDALSO focusItem <= __APP_ITEM_SCROLL THEN
                                __App_TuiStepItem focusItem, -1, shiftDown
                            ELSEIF focusItem > __APP_ITEM_BTN_OPEN THEN
                                focusItem = focusItem - 1
                            ELSE
                                focusItem = __APP_ITEM_BTN_QUIT
                            END IF
                            dirty = _TRUE

                        CASE _KEY_RIGHT
                            IF focusItem >= __APP_ITEM_WIDTH _ANDALSO focusItem <= __APP_ITEM_SCROLL THEN
                                __App_TuiStepItem focusItem, 1, shiftDown
                            ELSEIF focusItem < __APP_ITEM_BTN_QUIT THEN
                                focusItem = focusItem + 1
                            ELSE
                                focusItem = __APP_ITEM_BTN_OPEN
                            END IF
                            dirty = _TRUE

                        CASE __APP_KEY_PLUS, __APP_KEY_EQUAL
                            IF focusItem >= __APP_ITEM_WIDTH _ANDALSO focusItem <= __APP_ITEM_SCROLL THEN
                                __App_TuiStepItem focusItem, 1, shiftDown
                                dirty = _TRUE
                            END IF

                        CASE __APP_KEY_MINUS, __APP_KEY_UNDERSCORE
                            IF focusItem >= __APP_ITEM_WIDTH _ANDALSO focusItem <= __APP_ITEM_SCROLL THEN
                                __App_TuiStepItem focusItem, -1, shiftDown
                                dirty = _TRUE
                            END IF

                        CASE ASC_0 TO ASC_9
                            IF __App_TuiIsNumericItem(focusItem) THEN
                                isEditing = _TRUE
                                editBuf = CHR$(keyCode)
                                editCursorOn = _TRUE
                                lastBlinkTick = Time_GetMilliseconds
                                dirty = _TRUE
                            END IF

                        CASE __APP_KEY_SPACE, __APP_KEY_ENTER
                            SELECT CASE focusItem
                                CASE __APP_ITEM_BTN_OPEN
                                    nextEvent = __APP_EVENT_LOAD
                                CASE __APP_ITEM_BTN_RESET
                                    __App_ResetDefaults
                                    dirty = _TRUE
                                CASE __APP_ITEM_BTN_HELP
                                    showHelp = _TRUE
                                    helpPressActive = _FALSE
                                    dirty = _TRUE
                                CASE __APP_ITEM_BTN_QUIT
                                    nextEvent = __APP_EVENT_QUIT
                                CASE ELSE
                                    IF __App_TuiIsNumericItem(focusItem) THEN
                                        isEditing = _TRUE
                                        SELECT CASE focusItem
                                            CASE __APP_ITEM_WIDTH: editBuf = _TOSTR$(__App_State.canvasCols)
                                            CASE __APP_ITEM_HEIGHT: editBuf = _TOSTR$(__App_State.canvasRows)
                                            CASE __APP_ITEM_SPEED: editBuf = _TOSTR$(__App_State.ansiCps)
                                        END SELECT
                                        editCursorOn = _TRUE
                                        lastBlinkTick = Time_GetMilliseconds
                                    ELSE
                                        __App_TuiStepItem focusItem, 1, _FALSE
                                    END IF
                                    dirty = _TRUE
                            END SELECT
                    END SELECT
                END IF
            END IF
        END IF

        ' Blink inline edit cursor at 500 ms
        IF isEditing THEN
            DIM nowBlink AS _UNSIGNED _INTEGER64: nowBlink = Time_GetMilliseconds
            IF nowBlink - lastBlinkTick >= __APP_EDIT_BLINK_MS THEN
                lastBlinkTick = nowBlink
                editCursorOn = NOT editCursorOn
                dirty = _TRUE
            END IF
        END IF

        IF nextEvent = __APP_EVENT_LOAD THEN
            ' Keep the unpressed main menu visible behind the native file dialog
            __App_TuiRenderMenu focusItem, hoverItem, hoverPart, 0, __APP_PART_NONE, isEditing, editBuf, editCursorOn, showHelp
            _DISPLAY
            DIM selectedList AS STRING
            selectedList = _OPENFILEDIALOG$(__APP_NAME, , "*.ans|*.ANS|*.asc|*.ASC|*.diz|*.DIZ|*.nfo|*.NFO|*.txt|*.TXT", "ANSI Art Files", _TRUE)
            IF LEN(selectedList) > 0 THEN
                __App_State.pendingFiles = selectedList
            ELSE
                nextEvent = __APP_EVENT_NONE
                DO WHILE _MOUSEINPUT
                LOOP
                prevMouseDown = _FALSE
                pressActive = _FALSE
                pressItem = 0
                pressPart = __APP_PART_NONE
                shownPressItem = 0
                shownPressPart = __APP_PART_NONE
                dirty = _TRUE
            END IF
        END IF

        IF dirty THEN
            __App_TuiRenderMenu focusItem, hoverItem, hoverPart, shownPressItem, shownPressPart, isEditing, editBuf, editCursorOn, showHelp
            _DISPLAY
            dirty = _FALSE
        END IF

        _LIMIT __APP_UPDATES_PER_SECOND
    LOOP WHILE nextEvent = __APP_EVENT_NONE

    ' Leave menuImage active in __App_State.canvasImage so transitions have no black flash
    _AUTODISPLAY

    __App_RunWelcomeScreen = nextEvent
END FUNCTION

''' @brief Applies configured cursor shape and visibility to an emulator instance.
''' @param emu ANSI emulator instance to configure.
SUB __App_ApplyCursorConfig (emu AS ANSIPrint)
    SHARED __App_State AS __App_StateData

    ANSIPrint_SetCursorBlink emu, __App_State.cursorBlink
    SELECT CASE __App_State.streamCursorMode
        CASE __APP_CURSOR_BLOCK
            ANSIPrint_SetCursorShape emu, ANSIPRINT_CURSOR_BLOCK
            ANSIPrint_SetCursorVisible emu, _TRUE
        CASE __APP_CURSOR_BAR
            ANSIPrint_SetCursorShape emu, ANSIPRINT_CURSOR_BAR
            ANSIPrint_SetCursorVisible emu, _TRUE
        CASE __APP_CURSOR_HIDDEN
            ANSIPrint_SetCursorShape emu, ANSIPRINT_CURSOR_UNDERLINE
            ANSIPrint_SetCursorVisible emu, _FALSE
        CASE ELSE
            ANSIPrint_SetCursorShape emu, ANSIPRINT_CURSOR_UNDERLINE
            ANSIPrint_SetCursorVisible emu, _TRUE
    END SELECT
END SUB

''' @brief Loads, streams with accurate raw-byte-rate timing, renders, and pans a single ANSI file.
''' @param fileName Path to the ANSI file to display.
''' @return The next application event code (__APP_EVENT_DRAW or __APP_EVENT_DROP).
FUNCTION __App_DisplayFile (fileName AS STRING) AS _BYTE
    SHARED __App_State AS __App_StateData

    __App_DisplayFile = __APP_EVENT_DRAW

    IF NOT _FILEEXISTS(fileName) THEN
        _MESSAGEBOX __APP_NAME, "Failed to load: " + fileName, "error"
        EXIT FUNCTION
    END IF

    DIM artBuffer AS STRING: artBuffer = _READFILE$(fileName)
    DIM artCols AS LONG: artCols = __App_State.canvasCols
    DIM artRows AS LONG: artRows = __App_State.canvasRows
    DIM fontSize AS LONG: fontSize = __App_State.canvasFontSize
    DIM iceColors AS _BYTE: iceColors = __App_State.iceColors

    IF __App_State.useSauce _ANDALSO SAUCE_IsPresent(artBuffer) THEN
        DIM sauceData AS SAUCE: SAUCE_Read artBuffer, sauceData
        artCols = ANSIPrint_GetSauceWidth(sauceData)
        artRows = ANSIPrint_GetSauceHeight(sauceData)
        fontSize = ANSIPrint_GetSauceFontHeight(sauceData)
        iceColors = ANSIPrint_GetSauceIceColors(sauceData)
    END IF

    __App_SetupCanvas artCols, artRows, fontSize

    ANSIPrint_Create __App_State.ansiEmu, artCols, artRows
    ANSIPrint_SetIceColors __App_State.ansiEmu, iceColors
    ANSIPrint_SetMusicEnabled __App_State.ansiEmu, __App_State.musicEnabled
    ANSIPrint_SetAutoWrap __App_State.ansiEmu, __App_State.autoWrap
    ANSIPrint_SetScrollEnabled __App_State.ansiEmu, __App_State.scrollEnabled
    ANSIPrint_SetScrollbackLimit __App_State.ansiEmu, __App_State.scrollbackLimit
    __App_ApplyCursorConfig __App_State.ansiEmu

    DIM baseName AS STRING: baseName = Pathname_GetFileName(fileName)
    DIM artLen AS LONG: artLen = LEN(artBuffer)
    DIM bytePos AS LONG: bytePos = 1
    DIM isDone AS _BYTE: isDone = (artLen = 0)
    DIM isPaused AS _BYTE: isPaused = _FALSE
    DIM followBottom AS _BYTE: followBottom = _TRUE

    DIM viewLeftCol AS LONG: viewLeftCol = 1
    DIM viewTopRow AS LONG: viewTopRow = 1
    DIM maxViewLeft AS LONG: maxViewLeft = artCols - __App_State.viewCols + 1
    IF maxViewLeft < 1 THEN maxViewLeft = 1
    DIM maxViewTop AS LONG: maxViewTop = artRows - __App_State.viewRows + 1
    IF maxViewTop < 1 THEN maxViewTop = 1

    DIM byteBudget AS DOUBLE: byteBudget = 0#
    DIM lastTick AS _UNSIGNED _INTEGER64: lastTick = Time_GetMilliseconds
    DIM lastTitle AS STRING: lastTitle = _STR_EMPTY

    DO
        DIM nowTick AS _UNSIGNED _INTEGER64: nowTick = Time_GetMilliseconds
        DIM elapsedMs AS _UNSIGNED _INTEGER64: elapsedMs = nowTick - lastTick
        lastTick = nowTick

        DIM keyCode AS LONG: keyCode = _KEYHIT
        DIM titleDirty AS _BYTE: titleDirty = _FALSE

        IF _TOTALDROPPEDFILES > 0 THEN
            __App_DisplayFile = __APP_EVENT_DROP
            EXIT DO
        ELSEIF keyCode = _KEY_ESC THEN
            EXIT DO
        ELSEIF keyCode = __APP_KEY_SHIFT_DELETE THEN
            IF _MESSAGEBOX(__APP_NAME, "Are you sure you want to delete " + fileName + " permanently?", "yesno", "question", 0) = 1 THEN
                KILL fileName
                EXIT DO
            END IF
            lastTick = Time_GetMilliseconds
        ELSEIF keyCode = __APP_KEY_SPACE THEN
            IF NOT isDone THEN
                isPaused = NOT isPaused
                lastTick = Time_GetMilliseconds
                titleDirty = _TRUE
            END IF
        ELSEIF keyCode = __APP_KEY_UPPER_M _ORELSE keyCode = __APP_KEY_LOWER_M THEN
            __App_State.musicEnabled = NOT __App_State.musicEnabled
            ANSIPrint_SetMusicEnabled __App_State.ansiEmu, __App_State.musicEnabled
            titleDirty = _TRUE
        ELSEIF keyCode = __APP_KEY_UPPER_B _ORELSE keyCode = __APP_KEY_LOWER_B THEN
            __App_State.ansiCps = __App_NextBaudPreset(__App_State.ansiCps)
            titleDirty = _TRUE
        ELSEIF keyCode = __APP_KEY_PLUS _ORELSE keyCode = __APP_KEY_EQUAL THEN
            __App_State.ansiCps = __App_State.ansiCps + __APP_ANSI_CPS_STEP
            IF __App_State.ansiCps > __APP_UI_CPS_MAX THEN __App_State.ansiCps = __APP_UI_CPS_MAX
            titleDirty = _TRUE
        ELSEIF keyCode = __APP_KEY_MINUS _ORELSE keyCode = __APP_KEY_UNDERSCORE THEN
            __App_State.ansiCps = __App_State.ansiCps - __APP_ANSI_CPS_STEP
            IF __App_State.ansiCps < __APP_ANSI_CPS_MIN THEN __App_State.ansiCps = __APP_ANSI_CPS_MIN
            titleDirty = _TRUE
        ELSEIF keyCode = _KEY_UP THEN
            viewTopRow = viewTopRow - 1
            followBottom = _FALSE
            titleDirty = _TRUE
        ELSEIF keyCode = _KEY_DOWN THEN
            viewTopRow = viewTopRow + 1
            titleDirty = _TRUE
        ELSEIF keyCode = _KEY_LEFT THEN
            viewLeftCol = viewLeftCol - 1
            titleDirty = _TRUE
        ELSEIF keyCode = _KEY_RIGHT THEN
            viewLeftCol = viewLeftCol + 1
            titleDirty = _TRUE
        ELSEIF keyCode = __APP_KEY_PGUP THEN
            DIM pgStepUp AS LONG: pgStepUp = __App_State.viewRows - 1
            IF pgStepUp < 1 THEN pgStepUp = 1
            viewTopRow = viewTopRow - pgStepUp
            followBottom = _FALSE
            titleDirty = _TRUE
        ELSEIF keyCode = __APP_KEY_PGDN THEN
            DIM pgStepDn AS LONG: pgStepDn = __App_State.viewRows - 1
            IF pgStepDn < 1 THEN pgStepDn = 1
            viewTopRow = viewTopRow + pgStepDn
            titleDirty = _TRUE
        ELSEIF keyCode = __APP_KEY_HOME THEN
            viewLeftCol = 1
            IF _KEYDOWN(__APP_KEY_LCTRL) _ORELSE _KEYDOWN(__APP_KEY_RCTRL) THEN
                viewTopRow = 1 - ANSIPrint_GetScrollbackCount(__App_State.ansiEmu)
            ELSE
                viewTopRow = 1
            END IF
            followBottom = _FALSE
            titleDirty = _TRUE
        ELSEIF keyCode = __APP_KEY_END THEN
            viewTopRow = maxViewTop
            followBottom = _TRUE
            titleDirty = _TRUE
        END IF

        ' Feed raw bytes paced at bytes/sec (escape-sequence delays such as ESC[s consume accurate time)
        IF (NOT isDone) _ANDALSO (NOT isPaused) THEN
            DIM bytesToFeed AS LONG: bytesToFeed = __App_CalcBytesToFeed(elapsedMs, __App_State.ansiCps, byteBudget)
            DIM k AS LONG
            FOR k = 1 TO bytesToFeed
                IF bytePos > artLen THEN
                    isDone = _TRUE
                    EXIT FOR
                END IF
                IF NOT ANSIPrint_WriteByte(__App_State.ansiEmu, ASC(artBuffer, bytePos)) THEN
                    bytePos = artLen + 1
                    isDone = _TRUE
                    EXIT FOR
                END IF
                bytePos = bytePos + 1
            NEXT k

            IF bytePos > artLen THEN isDone = _TRUE
            IF isDone THEN
                ANSIPrint_SetCursorVisible __App_State.ansiEmu, _FALSE
                titleDirty = _TRUE
            END IF

            ' Resync clock if foreground MF ANSI Music blocked during this frame
            lastTick = Time_GetMilliseconds
        END IF

        ' Follow cursor vertically while streaming oversized canvases until user pans manually
        IF (NOT isDone) _ANDALSO followBottom _ANDALSO artRows > __App_State.viewRows THEN
            DIM curRow AS LONG: curRow = ANSIPrint_GetCursorRow(__App_State.ansiEmu)
            IF curRow > viewTopRow + __App_State.viewRows - 1 THEN
                viewTopRow = curRow - __App_State.viewRows + 1
                titleDirty = _TRUE
            ELSEIF curRow < viewTopRow THEN
                viewTopRow = curRow
                titleDirty = _TRUE
            END IF
        END IF

        ' Clamp viewport within scrollback and canvas boundaries
        DIM scrollCount AS LONG: scrollCount = ANSIPrint_GetScrollbackCount(__App_State.ansiEmu)
        DIM minViewTop AS LONG: minViewTop = 1 - scrollCount
        viewLeftCol = _CLAMP(viewLeftCol, 1, maxViewLeft)
        viewTopRow = _CLAMP(viewTopRow, minViewTop, maxViewTop)

        ANSIPrint_UpdateBlink __App_State.ansiEmu
        IF ANSIPrint_IsDirty(__App_State.ansiEmu) _ORELSE titleDirty THEN
            ANSIPrint_Render __App_State.ansiEmu, __App_State.canvasImage, viewLeftCol, viewTopRow
        END IF

        DIM newTitle AS STRING
        newTitle = __App_FormatViewerTitle(baseName, ANSIPrint_GetWindowTitle(__App_State.ansiEmu), artCols, artRows, isDone, isPaused, viewLeftCol, viewTopRow, scrollCount)
        IF newTitle <> lastTitle THEN
            _TITLE newTitle
            lastTitle = newTitle
        END IF

        _LIMIT __APP_UPDATES_PER_SECOND
    LOOP

    _TITLE __App_FormatWelcomeTitle
END FUNCTION

''' @brief Parses command-line options and displays any specified files.
''' @return The next application event code (__APP_EVENT_*).
FUNCTION __App_ProcessCommandLine () AS _BYTE
    SHARED __App_State AS __App_StateData

    DIM nextEvent AS _BYTE: nextEvent = __APP_EVENT_NONE

    IF Args_GetArgumentIndex("?") > 0 _ORELSE Args_GetArgumentIndex("h") > 0 _ORELSE Args_GetArgumentIndex("help") > 0 THEN
        _MESSAGEBOX __APP_NAME, __APP_NAME + " " + __APP_VERSION_TEXT + _CHR_CR + _
            "Syntax: ANSIPrint64 [options] [file ...]" + STRING$(2, _ASC_CR) + _
            "  -w, --width <n>        Default canvas width (1-999, default 80)" + _CHR_CR + _
            "  -r, --rows <n>         Default canvas height (1-999, default 25)" + _CHR_CR + _
            "  -f, --font <n>         Font height: 8, 14, or 16 (default 16)" + _CHR_CR + _
            "  -t, --text             Render in native SCREEN 0 text mode" + _CHR_CR + _
            "  -c, --cursor <mode>    underline | block | bar | hidden" + _CHR_CR + _
            "  -k, --no-cursor-blink  Steady cursor while streaming" + _CHR_CR + _
            "  -s, --speed <n>        Raw bytes/sec, 0=unlimited (default 3600)" + _CHR_CR + _
            "  -m, --no-music         Disable ANSI Music and BEL audio" + _CHR_CR + _
            "  -i, --no-sauce         Ignore SAUCE metadata overrides" + _CHR_CR + _
            "  -b, --blink            Use 500 ms blink (iCE colors OFF)" + _CHR_CR + _
            "  -l, --scrollback <n>   Max scrollback rows, 0=unlimited" + _CHR_CR + _
            "  -n, --no-wrap          Disable default auto-wrap (DECAWM)" + _CHR_CR + _
            "  -x, --no-scroll        Disable linefeed scrolling at bottom row" + _CHR_CR + _
            "  -h, --help, -?         Show this help message" + STRING$(2, _ASC_CR) + _
            "Copyright (c) 2026, Samuel Gomes" + STRING$(2, _ASC_CR) + _
            "https://github.com/a740g/", "info"

        nextEvent = __APP_EVENT_QUIT
    ELSE
        DIM argName AS STRING
        DIM argIndex AS LONG: argIndex = 1
        CONST __APP_CLI_FLAGS = "w|width|r|rows|f|font|t|text|c|cursor|k|no-cursor-blink|s|speed|m|no-music|i|no-sauce|b|blink|l|scrollback|n|no-wrap|x|no-scroll"

        DO
            argName = Args_GetArgumentName(__APP_CLI_FLAGS, argIndex)

            SELECT CASE argName
                CASE _STR_EMPTY
                    EXIT DO

                CASE "w", "width"
                    IF argIndex < _COMMANDCOUNT THEN
                        argIndex = argIndex + 1
                        __App_State.canvasCols = _CLAMP(VAL(COMMAND$(argIndex)), __APP_CANVAS_WIDTH_MIN, __APP_UI_WIDTH_MAX)
                    END IF

                CASE "r", "rows"
                    IF argIndex < _COMMANDCOUNT THEN
                        argIndex = argIndex + 1
                        __App_State.canvasRows = _CLAMP(VAL(COMMAND$(argIndex)), __APP_CANVAS_HEIGHT_MIN, __APP_UI_HEIGHT_MAX)
                    END IF

                CASE "f", "font"
                    IF argIndex < _COMMANDCOUNT THEN
                        argIndex = argIndex + 1
                        __App_State.canvasFontSize = VAL(COMMAND$(argIndex))
                        IF __App_State.canvasFontSize <> __APP_CANVAS_FONT_ALT _ANDALSO __App_State.canvasFontSize <> __APP_CANVAS_FONT_EGA THEN
                            __App_State.canvasFontSize = __APP_CANVAS_FONT_DEFAULT
                        END IF
                    END IF

                CASE "t", "text"
                    __App_State.renderMode = __APP_RENDER_TEXT0

                CASE "c", "cursor"
                    IF argIndex < _COMMANDCOUNT THEN
                        argIndex = argIndex + 1
                        SELECT CASE LCASE$(_TRIM$(COMMAND$(argIndex)))
                            CASE "block"
                                __App_State.streamCursorMode = __APP_CURSOR_BLOCK
                            CASE "bar"
                                __App_State.streamCursorMode = __APP_CURSOR_BAR
                            CASE "hidden"
                                __App_State.streamCursorMode = __APP_CURSOR_HIDDEN
                            CASE ELSE
                                __App_State.streamCursorMode = __APP_CURSOR_UNDERLINE
                        END SELECT
                    END IF

                CASE "k", "no-cursor-blink"
                    __App_State.cursorBlink = _FALSE

                CASE "s", "speed"
                    IF argIndex < _COMMANDCOUNT THEN
                        argIndex = argIndex + 1
                        __App_State.ansiCps = _CLAMP(VAL(COMMAND$(argIndex)), __APP_ANSI_CPS_MIN, __APP_UI_CPS_MAX)
                    END IF

                CASE "m", "no-music"
                    __App_State.musicEnabled = _FALSE

                CASE "i", "no-sauce"
                    __App_State.useSauce = _FALSE

                CASE "b", "blink"
                    __App_State.iceColors = _FALSE

                CASE "l", "scrollback"
                    IF argIndex < _COMMANDCOUNT THEN
                        argIndex = argIndex + 1
                        __App_State.scrollbackLimit = VAL(COMMAND$(argIndex))
                        IF __App_State.scrollbackLimit < 0 THEN __App_State.scrollbackLimit = 0
                    END IF

                CASE "n", "no-wrap"
                    __App_State.autoWrap = _FALSE

                CASE "x", "no-scroll"
                    __App_State.scrollEnabled = _FALSE

                CASE ELSE
                    nextEvent = __App_DisplayFile(COMMAND$(argIndex))
                    IF nextEvent <> __APP_EVENT_DRAW THEN EXIT DO
            END SELECT

            argIndex = argIndex + 1
        LOOP WHILE LEN(argName) > 0
    END IF

    __App_ProcessCommandLine = nextEvent
END FUNCTION

''' @brief Displays all files dropped onto the application window.
''' @return The next application event code (__APP_EVENT_*).
FUNCTION __App_ProcessDroppedFiles () AS _BYTE
    DIM dropCount AS LONG: dropCount = _TOTALDROPPEDFILES
    DIM nextEvent AS _BYTE: nextEvent = __APP_EVENT_NONE
    IF dropCount <= 0 THEN EXIT FUNCTION

    REDIM fileNames(1 TO dropCount) AS STRING
    DIM i AS LONG

    FOR i = 1 TO dropCount
        fileNames(i) = _DROPPEDFILE(i)
    NEXT i
    _FINISHDROP

    FOR i = LBOUND(fileNames) TO UBOUND(fileNames)
        nextEvent = __App_DisplayFile(fileNames(i))
        IF nextEvent <> __APP_EVENT_DRAW THEN EXIT FOR
    NEXT i

    __App_ProcessDroppedFiles = nextEvent
END FUNCTION

''' @brief Opens any queued file selections (or prompts via dialog) and displays each file.
''' @return The next application event code (__APP_EVENT_*).
FUNCTION __App_ProcessSelectedFiles () AS _BYTE
    SHARED __App_State AS __App_StateData

    DIM selectedList AS STRING: selectedList = __App_State.pendingFiles
    __App_State.pendingFiles = _STR_EMPTY
    DIM nextEvent AS _BYTE: nextEvent = __APP_EVENT_NONE

    IF LEN(selectedList) = 0 THEN
        selectedList = _OPENFILEDIALOG$(__APP_NAME, , "*.ans|*.ANS|*.asc|*.ASC|*.diz|*.DIZ|*.nfo|*.NFO|*.txt|*.TXT", "ANSI Art Files", _TRUE)
    END IF
    IF LEN(selectedList) = 0 THEN EXIT FUNCTION

    REDIM fileNames(0 TO 0) AS STRING
    DIM i AS LONG, tokenCount AS LONG

    tokenCount = String_Tokenize(selectedList, "|", _STR_EMPTY, _FALSE, fileNames())

    FOR i = 0 TO tokenCount - 1
        nextEvent = __App_DisplayFile(fileNames(i))
        IF nextEvent <> __APP_EVENT_DRAW THEN EXIT FOR
    NEXT i

    __App_ProcessSelectedFiles = nextEvent
END FUNCTION
