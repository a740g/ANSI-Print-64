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
$VERSIONINFO:FILEVERSION#=3,1,0,0
$VERSIONINFO:PRODUCTVERSION#=3,1,0,0
$EXEICON:'./ANSIPrint64.ico'

$RESIZE:SMOOTH

$COLOR:32

'$INCLUDE:'ANSIPrint.bi'
'$INCLUDE:'Args.bi'
'$INCLUDE:'Asc.bi'
'$INCLUDE:'Pathname.bi'
'$INCLUDE:'SAUCE.bi'
'$INCLUDE:'String.bi'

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
CONST __APP_UPDATES_PER_SECOND& = 30&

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
CONST __APP_KEY_UPPER_F& = ASC_UPPER_F
CONST __APP_KEY_UNDERSCORE& = _ASC_UNDERSCORE
CONST __APP_KEY_LOWER_F& = ASC_LOWER_F
CONST __APP_KEY_SHIFT_DELETE& = 21248&

TYPE __App_StateData
    canvasImage AS LONG
    canvasCols AS LONG
    canvasRows AS LONG
    canvasFontSize AS LONG
    ansiCps AS LONG
    ansiEmu AS ANSIPrint
END TYPE

DIM __App_State AS __App_StateData

'-----------------------------------------------------------------------------------------------------------------------
' IMPLEMENTATION INCLUDES
'-----------------------------------------------------------------------------------------------------------------------
'$INCLUDE:'ANSIPrint.bm'
'$INCLUDE:'Args.bm'
'$INCLUDE:'Asc.bm'
'$INCLUDE:'Pathname.bm'
'$INCLUDE:'SAUCE.bm'
'$INCLUDE:'String.bm'

'-----------------------------------------------------------------------------------------------------------------------
' PROGRAM ENTRY POINT - Initializes viewer state and dispatches the main event loop.
'-----------------------------------------------------------------------------------------------------------------------
CHDIR _STARTDIR$
__App_State.ansiCps = __APP_ANSI_CPS_DEFAULT
__App_State.canvasCols = __APP_CANVAS_WIDTH_DEFAULT
__App_State.canvasRows = __APP_CANVAS_HEIGHT_DEFAULT
__App_State.canvasFontSize = __APP_CANVAS_FONT_DEFAULT
__App_SetupCanvas
_TITLE __APP_NAME + " " + _OS$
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

''' @brief Recreates the display canvas image from the current viewer state.
SUB __App_SetupCanvas ()
    SHARED __App_State AS __App_StateData

    IF __App_State.canvasImage < _INVALID_IMAGE THEN
        SCREEN 0
        _FREEIMAGE __App_State.canvasImage
        __App_State.canvasImage = 0
    END IF

    IF __App_State.canvasCols < __APP_CANVAS_WIDTH_MIN THEN __App_State.canvasCols = __APP_CANVAS_WIDTH_MIN
    IF __App_State.canvasRows < __APP_CANVAS_HEIGHT_MIN THEN __App_State.canvasRows = __APP_CANVAS_HEIGHT_MIN

    DIM newCanvas AS LONG
    newCanvas = _NEWIMAGE(8 * __App_State.canvasCols, __App_State.canvasFontSize * __App_State.canvasRows * (1 - (__App_State.canvasFontSize = __APP_CANVAS_FONT_ALT)), 32)
    IF newCanvas >= _INVALID_IMAGE THEN
        _MESSAGEBOX __APP_NAME, "Failed to allocate canvas (" + _TOSTR$(__App_State.canvasCols) + "x" + _TOSTR$(__App_State.canvasRows) + ").", "error"
        __App_State.canvasCols = __APP_CANVAS_WIDTH_DEFAULT
        __App_State.canvasRows = __APP_CANVAS_HEIGHT_DEFAULT
        __App_State.canvasFontSize = __APP_CANVAS_FONT_DEFAULT
        newCanvas = _NEWIMAGE(8 * __App_State.canvasCols, __App_State.canvasFontSize * __App_State.canvasRows, 32)
    END IF

    __App_State.canvasImage = newCanvas
    SCREEN __App_State.canvasImage
    _FONT __App_State.canvasFontSize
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

''' @brief Loads and renders a single ANSI art file and waits for user input.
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

    IF SAUCE_IsPresent(artBuffer) THEN
        DIM sauceData AS SAUCE: SAUCE_Read artBuffer, sauceData
        __App_State.canvasCols = ANSIPrint_GetWidth(sauceData)
        __App_State.canvasRows = ANSIPrint_GetHeight(sauceData)
        __App_State.canvasFontSize = ANSIPrint_GetFontHeight(sauceData)
    END IF

    __App_SetupCanvas

    _TITLE __APP_NAME + " - " + Pathname_GetFileName(fileName)

    COLOR DarkGray, Black
    CLS
    ANSIPrint_ResetEmulator __App_State.ansiEmu
    ANSIPrint_SetEmulationSpeed __App_State.ansiEmu, __App_State.ansiCps
    DIM ignoredResult AS _BYTE: ignoredResult = ANSIPrint_PrintString(__App_State.ansiEmu, artBuffer)

    _TITLE __APP_NAME + " - [ESC to EXIT] - " + Pathname_GetFileName(fileName)

    DIM keyCode AS LONG
    DO
        keyCode = _KEYHIT

        IF _TOTALDROPPEDFILES > 0 THEN
            __App_DisplayFile = __APP_EVENT_DROP
            EXIT DO
        ELSEIF keyCode = __APP_KEY_SHIFT_DELETE THEN
            IF _MESSAGEBOX(__APP_NAME, "Are you sure you want to delete " + fileName + " permanently?", "yesno", "question", 0) = 1 THEN
                KILL fileName
                EXIT DO
            END IF
        END IF

        _LIMIT __APP_UPDATES_PER_SECOND
    LOOP UNTIL keyCode = _KEY_ESC

    _TITLE __APP_NAME + " " + _OS$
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
            "  -f/--fontheight x : Font height" + _CHR_CR + _
            "  -s/--speed x      : Characters / second" + _CHR_CR + _
            "  -?                : Shows this message" + STRING$(2, _ASC_CR) + _
            "Copyright (c) 2026, Samuel Gomes" + STRING$(2, _ASC_CR) + _
            "https://github.com/a740g/", "info"

        nextEvent = __APP_EVENT_QUIT
    ELSE
        DIM argName AS STRING
        DIM argIndex AS LONG: argIndex = 1

        DO
            argName = Args_GetArgumentName("w|width|h|height|f|fontheight|s|speed", argIndex)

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
