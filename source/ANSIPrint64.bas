'-----------------------------------------------------------------------------------------------------------------------
' QB64-PE ANSI emulator demo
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
$VERSIONINFO:FILEVERSION#=4,0,0,0
$VERSIONINFO:PRODUCTVERSION#=4,0,0,0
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
CONST __APP_UPDATES_PER_SECOND& = 60&
CONST __APP_MAX_FRAME_MS~&& = 100~&&
CONST __APP_BAUD_PRESET_COUNT& = 9&
CONST __APP_CELL_WIDTH& = 8&

' Program events
CONST __APP_EVENT_NONE%% = 0%%
CONST __APP_EVENT_QUIT%% = 1%%
CONST __APP_EVENT_CMDS%% = 2%%
CONST __APP_EVENT_LOAD%% = 3%%
CONST __APP_EVENT_DROP%% = 4%%
CONST __APP_EVENT_DRAW%% = 5%%

' Key codes
CONST __APP_KEY_PLUS& = _ASC_PLUS
CONST __APP_KEY_MINUS& = _ASC_MINUS
CONST __APP_KEY_EQUAL& = _ASC_EQUAL
CONST __APP_KEY_UNDERSCORE& = _ASC_UNDERSCORE
CONST __APP_KEY_UPPER_B& = ASC_UPPER_B
CONST __APP_KEY_LOWER_B& = ASC_LOWER_B
CONST __APP_KEY_UPPER_F& = ASC_UPPER_F
CONST __APP_KEY_LOWER_F& = ASC_LOWER_F
CONST __APP_KEY_UPPER_M& = ASC_UPPER_M
CONST __APP_KEY_LOWER_M& = ASC_LOWER_M
CONST __APP_KEY_SPACE& = _ASC_SPACE
CONST __APP_KEY_HOME& = 18176&
CONST __APP_KEY_PGUP& = 18688&
CONST __APP_KEY_END& = 20224&
CONST __APP_KEY_PGDN& = 20736&
CONST __APP_KEY_SHIFT_DELETE& = 21248&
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
    ansiEmu AS ANSIPrint
END TYPE

DIM __App_State AS __App_StateData
DIM __App_BaudPresets(1 TO __APP_BAUD_PRESET_COUNT) AS LONG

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

__App_State.ansiCps = __APP_ANSI_CPS_DEFAULT
__App_State.musicEnabled = _TRUE
__App_State.canvasCols = __APP_CANVAS_WIDTH_DEFAULT
__App_State.canvasRows = __APP_CANVAS_HEIGHT_DEFAULT
__App_State.canvasFontSize = __APP_CANVAS_FONT_DEFAULT
__App_SetupCanvas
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
SYSTEM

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

''' @brief Returns the music ON/OFF status text for window titles.
''' @return "ON" when musicEnabled is _TRUE, otherwise "OFF".
FUNCTION __App_MusicLabel () AS STRING
    SHARED __App_State AS __App_StateData

    IF __App_State.musicEnabled THEN
        __App_MusicLabel = "ON"
    ELSE
        __App_MusicLabel = "OFF"
    END IF
END FUNCTION

''' @brief Formats the welcome screen window title including the ANSI Music toggle state.
''' @return Window title string.
FUNCTION __App_FormatWelcomeTitle () AS STRING
    __App_FormatWelcomeTitle = __APP_NAME + " " + _OS$ + " [Music: " + __App_MusicLabel + " (M)]"
END FUNCTION

''' @brief Formats the viewer window title including playback, music, speed, OSC title, and viewport slice.
''' @param fileName Base file name being viewed.
''' @param oscTitle Optional title set by OSC 0/2.
''' @param isDone _TRUE once EOF has been reached.
''' @param isPaused _TRUE while streaming is paused.
''' @param viewLeftCol 1-based leftmost visible column.
''' @param viewTopRow 1-based topmost visible row (<= 0 when scrolled into scrollback).
''' @param scrollCount Number of rows currently in scrollback history.
''' @return Formatted window title string.
FUNCTION __App_FormatViewerTitle (fileName AS STRING, oscTitle AS STRING, isDone AS _BYTE, isPaused AS _BYTE, viewLeftCol AS LONG, viewTopRow AS LONG, scrollCount AS LONG) AS STRING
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

    DIM title AS STRING: title = __APP_NAME + " - [" + stateText + " | Music: " + __App_MusicLabel + "] - " + label

    DIM isOversized AS _BYTE
    isOversized = (__App_State.canvasCols > __App_State.viewCols _ORELSE __App_State.canvasRows > __App_State.viewRows _ORELSE viewTopRow < 1 _ORELSE scrollCount > 0)
    IF isOversized THEN
        DIM viewRight AS LONG: viewRight = viewLeftCol + __App_State.viewCols - 1
        DIM viewBottom AS LONG: viewBottom = viewTopRow + __App_State.viewRows - 1
        title = title + " [col " + _TOSTR$(viewLeftCol) + ".." + _TOSTR$(viewRight) + "/" + _TOSTR$(__App_State.canvasCols) + _
            ", row " + _TOSTR$(viewTopRow) + ".." + _TOSTR$(viewBottom) + "/" + _TOSTR$(__App_State.canvasRows) + "]"
    END IF

    __App_FormatViewerTitle = title
END FUNCTION

''' @brief Recreates the display viewport image fitted safely within desktop dimensions.
SUB __App_SetupCanvas ()
    SHARED __App_State AS __App_StateData

    IF __App_State.canvasImage < _INVALID_IMAGE THEN
        SCREEN 0
        _FREEIMAGE __App_State.canvasImage
        __App_State.canvasImage = 0
    END IF

    IF __App_State.canvasCols < __APP_CANVAS_WIDTH_MIN THEN __App_State.canvasCols = __APP_CANVAS_WIDTH_MIN
    IF __App_State.canvasRows < __APP_CANVAS_HEIGHT_MIN THEN __App_State.canvasRows = __APP_CANVAS_HEIGHT_MIN

    DIM cellH AS LONG: cellH = __App_State.canvasFontSize
    IF cellH <> __APP_CANVAS_FONT_ALT _ANDALSO cellH <> __APP_CANVAS_FONT_EGA THEN cellH = __APP_CANVAS_FONT_DEFAULT

    DIM maxWinW AS LONG: maxWinW = (_DESKTOPWIDTH * 9) \ 10
    DIM maxWinH AS LONG: maxWinH = (_DESKTOPHEIGHT * 9) \ 10
    IF maxWinW < __APP_CELL_WIDTH THEN maxWinW = 1024
    IF maxWinH < cellH THEN maxWinH = 768

    DIM vCols AS LONG: vCols = __App_State.canvasCols
    IF vCols * __APP_CELL_WIDTH > maxWinW THEN vCols = maxWinW \ __APP_CELL_WIDTH
    IF vCols < 1 THEN vCols = 1

    DIM vRows AS LONG: vRows = __App_State.canvasRows
    IF vRows * cellH > maxWinH THEN vRows = maxWinH \ cellH
    IF vRows < 1 THEN vRows = 1

    DIM newCanvas AS LONG
    newCanvas = _NEWIMAGE(vCols * __APP_CELL_WIDTH, vRows * cellH, 32)
    IF newCanvas >= _INVALID_IMAGE THEN
        _MESSAGEBOX __APP_NAME, "Failed to allocate viewport (" + _TOSTR$(vCols) + "x" + _TOSTR$(vRows) + ").", "error"
        vCols = __APP_CANVAS_WIDTH_DEFAULT
        vRows = __APP_CANVAS_HEIGHT_DEFAULT
        cellH = __APP_CANVAS_FONT_DEFAULT
        newCanvas = _NEWIMAGE(vCols * __APP_CELL_WIDTH, vRows * cellH, 32)
    END IF

    __App_State.viewCols = vCols
    __App_State.viewRows = vRows
    __App_State.canvasFontSize = cellH
    __App_State.canvasImage = newCanvas
    SCREEN __App_State.canvasImage
    _FONT cellH
    LOCATE , , _FALSE
END SUB

''' @brief Displays the welcome screen and handles interactive configuration and launch actions.
''' @return The next application event code (__APP_EVENT_*).
FUNCTION __App_RunWelcomeScreen () AS _BYTE
    SHARED __App_State AS __App_StateData

    CONST __APP_WELCOME_ART_SIZE& = 3547&
    CONST __APP_WELCOME_ART_DATA = _
        "eNqsVkWiGzEMvUdRq3IbmklhNp8c5nym6ao732BOWvJVKjmKfqL6O6iAMY8y9PSmbOHpTSWrpfb305ta" + _
        "zf7eZ3n4Of6v2YjHVZtTP/efHAv4QzNUSy0vBAtl1xlcUzFTCW4BCrjFT4mQCiQqCPnWc7/J31KDq7gA" + _
        "vDCTA6zLD2NUwpR7GrhFOvoJtgXhvsXJ18hMjZ+lPr/8j2j6u+/44eNUwjSHJ2/YJwakwukSoc7BxVVB" + _
        "hH55YekN/SxMRRy4F9DHbU5uiCQv4YeQiJNI/AA/aJZaLAyb98gSTYZJ0qyWZEnFbn5cZQiRMEQlSxK7" + _
        "xv5woLH6HwoiRbhxFgXtd5Sz5LMVoUnZ/tKFCItbyr67NbuiVZTxYiEsYlN2TZxmyXyV/yFWgkt2NpfS" + _
        "HMNb8Edlo4INTsryJ6r5+mfbP+udtj9OTc8cn0Kj3TPTBXDtYT35WjtnxjrXL+1U5IiauBQlRHSIFA3P" + _
        "80tJysXKTI/jSQ7M5SmUYHzWPhVYwQyRiR1xE/Xyy4+1g93iZCgcR9kD5BQJzAJRpQ9E2tkofsTDawwH" + _
        "p9Ay7WZrITzenNg3lfpbFqBNaBsxFztE6M+lSJhrS3APB6TjA1LiBAk0GOLZCEpwMrwYwOFkMryIB3p8" + _
        "ODg/nEqkBP8QZzWlPLV6OSAdSXVxHwEj+rDYIVsRF5AV1xVSxv90MNSeadBZO6GYNsj1on1y2grH6nWz" + _
        "KW1EO4l78eUCQe9w6IogJcZtcFt0S5pElL6yStYc9fviYzzbiRmcmAlMR8achK4C9TStLRy4LJ/1u80f" + _
        "LLQRsRIvplXEm7BrEU4J0cVETpNFOFNkpWdFx3FV/o2qfRWk9qmUs7+vX4inQnFpcrZCYolCYlGJogLJ" + _
        "INgx1NnVwMDRL9gzoCgzr0TBJTU3H6vKRHMTg3Q0MZ/8vNTw/Jw0ZDEjAyNjA3Mjc1FeBgZGxgAGCQYQ" + _
        "YGT2dPJVCHN3ZEAFAJ80q0I="

    DIM welcomeImage AS LONG: welcomeImage = _NEWIMAGE(80 * 8, 16 * 25, 32)
    SCREEN welcomeImage
    _TITLE __App_FormatWelcomeTitle

    DIM artBuffer AS STRING: artBuffer = _INFLATE$(_BASE64DECODE$(__APP_WELCOME_ART_DATA), __APP_WELCOME_ART_SIZE)
    ANSIPrint_Print artBuffer

    DIM keyCode AS LONG, nextEvent AS _BYTE
    DO
        keyCode = _KEYHIT

        IF keyCode = _KEY_ESC THEN
            nextEvent = __APP_EVENT_QUIT

        ELSEIF _TOTALDROPPEDFILES > 0 THEN
            nextEvent = __APP_EVENT_DROP

        ELSEIF keyCode = _KEY_F1 THEN
            nextEvent = __APP_EVENT_LOAD

        ELSEIF keyCode = __APP_KEY_UPPER_F _ORELSE keyCode = __APP_KEY_LOWER_F THEN
            __App_State.canvasFontSize = (__APP_CANVAS_FONT_DEFAULT + __APP_CANVAS_FONT_ALT) - __App_State.canvasFontSize

        ELSEIF keyCode = __APP_KEY_UPPER_M _ORELSE keyCode = __APP_KEY_LOWER_M THEN
            __App_State.musicEnabled = NOT __App_State.musicEnabled
            _TITLE __App_FormatWelcomeTitle

        ELSEIF keyCode = __APP_KEY_UPPER_B _ORELSE keyCode = __APP_KEY_LOWER_B THEN
            __App_State.ansiCps = __App_NextBaudPreset(__App_State.ansiCps)

        ELSEIF keyCode = _KEY_UP THEN
            __App_State.canvasRows = __App_State.canvasRows + 1
            IF __App_State.canvasRows > __APP_UI_HEIGHT_MAX THEN __App_State.canvasRows = __APP_UI_HEIGHT_MAX

        ELSEIF keyCode = _KEY_DOWN THEN
            __App_State.canvasRows = __App_State.canvasRows - 1
            IF __App_State.canvasRows < __APP_CANVAS_HEIGHT_MIN THEN __App_State.canvasRows = __APP_CANVAS_HEIGHT_MIN

        ELSEIF keyCode = _KEY_LEFT THEN
            __App_State.canvasCols = __App_State.canvasCols - 1
            IF __App_State.canvasCols < __APP_CANVAS_WIDTH_MIN THEN __App_State.canvasCols = __APP_CANVAS_WIDTH_MIN

        ELSEIF keyCode = _KEY_RIGHT THEN
            __App_State.canvasCols = __App_State.canvasCols + 1
            IF __App_State.canvasCols > __APP_UI_WIDTH_MAX THEN __App_State.canvasCols = __APP_UI_WIDTH_MAX

        ELSEIF keyCode = __APP_KEY_PLUS _ORELSE keyCode = __APP_KEY_EQUAL THEN
            __App_State.ansiCps = __App_State.ansiCps + __APP_ANSI_CPS_STEP
            IF __App_State.ansiCps > __APP_UI_CPS_MAX THEN __App_State.ansiCps = __APP_UI_CPS_MAX

        ELSEIF keyCode = __APP_KEY_MINUS _ORELSE keyCode = __APP_KEY_UNDERSCORE THEN
            __App_State.ansiCps = __App_State.ansiCps - __APP_ANSI_CPS_STEP
            IF __App_State.ansiCps < __APP_ANSI_CPS_MIN THEN __App_State.ansiCps = __APP_ANSI_CPS_MIN
        END IF

        COLOR Yellow, Purple
        LOCATE 15, 56: PRINT USING "##"; __App_State.canvasFontSize
        LOCATE 17, 58: PRINT USING "###"; __App_State.canvasRows
        LOCATE 19, 57: PRINT USING "###"; __App_State.canvasCols
        LOCATE 21, 57: PRINT USING "#####"; __App_State.ansiCps

        _LIMIT __APP_UPDATES_PER_SECOND
    LOOP WHILE nextEvent = __APP_EVENT_NONE

    SCREEN 0
    _FREEIMAGE welcomeImage

    __App_RunWelcomeScreen = nextEvent
END FUNCTION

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
    DIM iceColors AS _BYTE: iceColors = _TRUE

    IF SAUCE_IsPresent(artBuffer) THEN
        DIM sauceData AS SAUCE: SAUCE_Read artBuffer, sauceData
        __App_State.canvasCols = ANSIPrint_GetSauceWidth(sauceData)
        __App_State.canvasRows = ANSIPrint_GetSauceHeight(sauceData)
        __App_State.canvasFontSize = ANSIPrint_GetSauceFontHeight(sauceData)
        iceColors = ANSIPrint_GetSauceIceColors(sauceData)
    END IF

    __App_SetupCanvas

    ANSIPrint_Create __App_State.ansiEmu, __App_State.canvasCols, __App_State.canvasRows
    ANSIPrint_SetIceColors __App_State.ansiEmu, iceColors
    ANSIPrint_SetMusicEnabled __App_State.ansiEmu, __App_State.musicEnabled
    ANSIPrint_SetCursorVisible __App_State.ansiEmu, _TRUE

    DIM baseName AS STRING: baseName = Pathname_GetFileName(fileName)
    DIM artLen AS LONG: artLen = LEN(artBuffer)
    DIM bytePos AS LONG: bytePos = 1
    DIM isDone AS _BYTE: isDone = (artLen = 0)
    DIM isPaused AS _BYTE: isPaused = _FALSE
    DIM followBottom AS _BYTE: followBottom = _TRUE

    DIM viewLeftCol AS LONG: viewLeftCol = 1
    DIM viewTopRow AS LONG: viewTopRow = 1
    DIM maxViewLeft AS LONG: maxViewLeft = __App_State.canvasCols - __App_State.viewCols + 1
    IF maxViewLeft < 1 THEN maxViewLeft = 1
    DIM maxViewTop AS LONG: maxViewTop = __App_State.canvasRows - __App_State.viewRows + 1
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
        IF (NOT isDone) _ANDALSO followBottom _ANDALSO __App_State.canvasRows > __App_State.viewRows THEN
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
        newTitle = __App_FormatViewerTitle(baseName, ANSIPrint_GetWindowTitle(__App_State.ansiEmu), isDone, isPaused, viewLeftCol, viewTopRow, scrollCount)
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

    IF Args_GetArgumentIndex("?") > 0 THEN
        _MESSAGEBOX __APP_NAME, __APP_NAME + _CHR_CR + _
            "Syntax: ANSIPrint64 [options] [ansi_art.ans]" + _CHR_CR + _
            "  -w/--width x      : Text canvas width" + _CHR_CR + _
            "  -h/--height x     : Text canvas height" + _CHR_CR + _
            "  -f/--fontheight x : Font height (8, 14, or 16)" + _CHR_CR + _
            "  -s/--speed x      : Raw bytes / second (0 = unlimited)" + _CHR_CR + _
            "  -n/--nomusic      : Disable ANSI Music playback" + _CHR_CR + _
            "  -?                : Shows this message" + STRING$(2, _ASC_CR) + _
            "Copyright (c) 2026, Samuel Gomes" + STRING$(2, _ASC_CR) + _
            "https://github.com/a740g/", "info"

        nextEvent = __APP_EVENT_QUIT
    ELSE
        DIM argName AS STRING
        DIM argIndex AS LONG: argIndex = 1

        DO
            argName = Args_GetArgumentName("w|width|h|height|f|fontheight|s|speed|n|nomusic", argIndex)

            SELECT CASE argName
                CASE _STR_EMPTY
                    EXIT DO

                CASE "w", "width"
                    argIndex = argIndex + 1
                    __App_State.canvasCols = VAL(COMMAND$(argIndex))
                    IF __App_State.canvasCols < __APP_CANVAS_WIDTH_MIN THEN __App_State.canvasCols = __APP_CANVAS_WIDTH_MIN

                CASE "h", "height"
                    argIndex = argIndex + 1
                    __App_State.canvasRows = VAL(COMMAND$(argIndex))
                    IF __App_State.canvasRows < __APP_CANVAS_HEIGHT_MIN THEN __App_State.canvasRows = __APP_CANVAS_HEIGHT_MIN

                CASE "f", "fontheight"
                    argIndex = argIndex + 1
                    __App_State.canvasFontSize = VAL(COMMAND$(argIndex))
                    IF __App_State.canvasFontSize <> __APP_CANVAS_FONT_ALT _ANDALSO __App_State.canvasFontSize <> __APP_CANVAS_FONT_EGA THEN
                        __App_State.canvasFontSize = __APP_CANVAS_FONT_DEFAULT
                    END IF

                CASE "s", "speed"
                    argIndex = argIndex + 1
                    __App_State.ansiCps = VAL(COMMAND$(argIndex))
                    IF __App_State.ansiCps < __APP_ANSI_CPS_MIN THEN __App_State.ansiCps = __APP_ANSI_CPS_MIN

                CASE "n", "nomusic"
                    __App_State.musicEnabled = _FALSE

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

''' @brief Prompts the user to select files and displays each selected file.
''' @return The next application event code (__APP_EVENT_*).
FUNCTION __App_ProcessSelectedFiles () AS _BYTE
    DIM selectedList AS STRING
    DIM nextEvent AS _BYTE: nextEvent = __APP_EVENT_NONE

    selectedList = _OPENFILEDIALOG$(__APP_NAME, , "*.ans|*.ANS|*.asc|*.ASC|*.diz|*.DIZ|*.nfo|*.NFO|*.txt|*.TXT", "ANSI Art Files", _TRUE)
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
