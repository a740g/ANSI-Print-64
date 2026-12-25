'-----------------------------------------------------------------------------------------------------------------------
' ANSI Escape Sequence Emulator
' Copyright (c) 2026 Samuel Gomes
'
' TODO:
'   https://learn.microsoft.com/en-us/windows/console/console-virtual-terminal-sequences#screen-colors
'   https://learn.microsoft.com/en-us/windows/console/console-virtual-terminal-sequences#window-title
'   https://learn.microsoft.com/en-us/windows/console/console-virtual-terminal-sequences#soft-reset
'   https://github.com/a740g/ANSIPrint/blob/master/docs/ansimtech.txt
'   https://conemu.github.io/en/AnsiEscapeCodes.html
'-----------------------------------------------------------------------------------------------------------------------

$INCLUDEONCE

$UNSTABLE:TYPEFIELDS

'$INCLUDE:'SAUCE.bi'

CONST __ANSIPRINT_ARG_COUNT& = 10&

TYPE __ANSIPrint_CursorPos
    col AS LONG
    row AS LONG
END TYPE

' Per-instance ANSI emulator state
TYPE ANSIPrint
    isInitialized AS _BYTE
    parserState AS _UNSIGNED _BYTE
    argIndex AS LONG
    _DYNAMIC args(1 TO __ANSIPRINT_ARG_COUNT) AS LONG
    privatePrefix AS _UNSIGNED _BYTE
    fgColor AS _UNSIGNED LONG
    fgMode AS _UNSIGNED _BYTE
    bgColor AS _UNSIGNED LONG
    bgMode AS _UNSIGNED _BYTE
    isBold AS _BYTE
    isBlink AS _BYTE
    isInvert AS _BYTE
    autoWrap AS _BYTE
    justWrapped AS _BYTE
    decPos AS __ANSIPrint_CursorPos
    scoPos AS __ANSIPrint_CursorPos
    lastChar AS _UNSIGNED _BYTE
    charsPerSecond AS LONG
    musicBuffer AS STRING
END TYPE

''' @brief Initializes an emulator instance and shared color lookup tables if not already initialized.
''' @param emu ANSI emulator instance to initialize.
DECLARE SUB ANSIPrint_InitializeEmulator (emu AS ANSIPrint)

''' @brief Resets an emulator instance to its default state.
''' @param emu ANSI emulator instance to reset.
DECLARE SUB ANSIPrint_ResetEmulator (emu AS ANSIPrint)

''' @brief Sets the emulation playback speed for an emulator instance.
''' @param emu ANSI emulator instance to configure.
''' @param charsPerSecond Rendering speed in characters per second (<= 0 disables throttling).
DECLARE SUB ANSIPrint_SetEmulationSpeed (emu AS ANSIPrint, charsPerSecond AS LONG)

''' @brief Processes a single byte through an ANSI escape sequence emulator instance.
''' @param emu ANSI emulator instance holding parser and attribute state.
''' @param ch Next byte from the ANSI stream.
''' @return _TRUE to continue processing, or _FALSE once EOF (SUB) has been reached.
''' @note Call ANSIPrint_InitializeEmulator or ANSIPrint_ResetEmulator before streaming bytes.
DECLARE FUNCTION ANSIPrint_PrintCharacter (emu AS ANSIPrint, ch AS _UNSIGNED _BYTE) AS _BYTE

''' @brief Processes an entire string through an ANSI escape sequence emulator instance.
''' @param emu ANSI emulator instance holding parser and attribute state.
''' @param text ANSI stream text to render.
''' @return _TRUE if the full string was processed, or _FALSE if EOF (SUB) was reached.
''' @note Call ANSIPrint_InitializeEmulator or ANSIPrint_ResetEmulator before rendering.
DECLARE FUNCTION ANSIPrint_PrintString (emu AS ANSIPrint, text AS STRING) AS _BYTE

''' @brief Renders an ANSI string using a temporary emulator instance and restores _CONTROLCHR and _PRINTMODE.
''' @param ansiText ANSI stream text to render.
DECLARE SUB ANSIPrint_Print (ansiText AS STRING)

''' @brief Sets the foreground or background color on the active text canvas.
''' @param colorValue Palette index (when isLegacy is _TRUE) or packed 32-bit RGB color (when isLegacy is _FALSE).
''' @param isBackground _TRUE to set the background color, _FALSE for the foreground color.
''' @param isLegacy _TRUE to look up colorValue in the 256-entry ANSI palette, _FALSE for direct RGB.
DECLARE SUB ANSIPrint_SetTextCanvasColor (colorValue AS _UNSIGNED LONG, isBackground AS _BYTE, isLegacy AS _BYTE)

''' @brief Returns the active text canvas width in character columns.
''' @return Number of characters per line.
DECLARE FUNCTION ANSIPrint_GetTextCanvasWidth () AS LONG

''' @brief Returns the active text canvas height in character rows.
''' @return Number of character lines.
DECLARE FUNCTION ANSIPrint_GetTextCanvasHeight () AS LONG

''' @brief Clears a rectangular character region using the active background color without moving the cursor.
''' @param leftCol Inclusive 1-based starting column.
''' @param topRow Inclusive 1-based starting row.
''' @param rightCol Inclusive 1-based ending column.
''' @param bottomRow Inclusive 1-based ending row.
DECLARE SUB ANSIPrint_ClearTextCanvasArea (leftCol AS LONG, topRow AS LONG, rightCol AS LONG, bottomRow AS LONG)

''' @brief Determines the recommended font height from a SAUCE record's TInfoS string.
''' @param sauceData SAUCE structure read from the ANSI file.
''' @return Font height in pixels (8, 14, or 16).
DECLARE FUNCTION ANSIPrint_GetFontHeight (sauceData AS SAUCE) AS _UNSIGNED _BYTE

''' @brief Returns the canvas width in columns stored in a SAUCE record.
''' @param sauceData SAUCE structure read from the ANSI file.
''' @return Stored width in columns, or 80 if unspecified.
DECLARE FUNCTION ANSIPrint_GetWidth (sauceData AS SAUCE) AS LONG

''' @brief Returns the canvas height in rows stored in a SAUCE record.
''' @param sauceData SAUCE structure read from the ANSI file.
''' @return Stored height in rows, or 25 if unspecified.
DECLARE FUNCTION ANSIPrint_GetHeight (sauceData AS SAUCE) AS LONG
