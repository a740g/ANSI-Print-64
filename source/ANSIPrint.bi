'-----------------------------------------------------------------------------------------------------------------------
' ANSI Escape Sequence Emulator (Backing Cell Grid + Decoupled _PRINTSTRING Renderer)
' Copyright (c) 2026 Samuel Gomes
'
' References:
'   https://learn.microsoft.com/en-us/windows/console/console-virtual-terminal-sequences
'   https://github.com/a740g/ANSI-Print-64/blob/main/docs/references/ansimtech.txt
'   https://github.com/a740g/ANSI-Print-64/blob/main/docs/references/nansi.txt
'   https://github.com/a740g/ANSI-Print-64/blob/main/docs/references/nnansi.txt
'   https://conemu.github.io/en/AnsiEscapeCodes.html
'-----------------------------------------------------------------------------------------------------------------------

$INCLUDEONCE

$UNSTABLE:TYPEFIELDS

'$INCLUDE:'SAUCE.bi'

' Cell attribute bit flags
CONST ANSIPRINT_ATTR_NONE~%% = 0~%%
CONST ANSIPRINT_ATTR_BOLD~%% = 1~%%
CONST ANSIPRINT_ATTR_DIM~%% = 2~%%
CONST ANSIPRINT_ATTR_ITALIC~%% = 4~%%
CONST ANSIPRINT_ATTR_UNDERLINE~%% = 8~%%
CONST ANSIPRINT_ATTR_BLINK~%% = 16~%%
CONST ANSIPRINT_ATTR_INVERT~%% = 32~%%
CONST ANSIPRINT_ATTR_CONCEAL~%% = 64~%%
CONST ANSIPRINT_ATTR_STRIKE~%% = 128~%%

' Cell color encoding modes
CONST ANSIPRINT_COLOR_LEGACY16~%% = 0~%%
CONST ANSIPRINT_COLOR_PALETTE256~%% = 1~%%
CONST ANSIPRINT_COLOR_RGB~%% = 2~%%

' Cursor shapes (DECSCUSR)
CONST ANSIPRINT_CURSOR_DEFAULT~%% = 0~%%
CONST ANSIPRINT_CURSOR_BLOCK~%% = 1~%%
CONST ANSIPRINT_CURSOR_UNDERLINE~%% = 2~%%
CONST ANSIPRINT_CURSOR_BAR~%% = 3~%%

' Line-wrap modes
CONST ANSIPRINT_WRAP_AUTO~%% = 0~%%
CONST ANSIPRINT_WRAP_VT100~%% = 1~%%

' Internal initial capacities
CONST __ANSIPRINT_INIT_ARGS& = 16&
CONST __ANSIPRINT_INIT_SCROLL_ROWS& = 64&
CONST __ANSIPRINT_INIT_SCROLL_CELLS& = 5120&

' 12-byte POD backing grid cell
TYPE ANSIPrint_Cell
    ch AS _UNSIGNED _BYTE
    fgMode AS _UNSIGNED _BYTE
    bgMode AS _UNSIGNED _BYTE
    attrs AS _UNSIGNED _BYTE
    fgColor AS _UNSIGNED LONG
    bgColor AS _UNSIGNED LONG
END TYPE

' Saved cursor and graphic rendition state for DECSC/DECSR and ?1049
TYPE __ANSIPrint_CursorState
    col AS LONG
    row AS LONG
    pendingWrap AS _BYTE
    fgMode AS _UNSIGNED _BYTE
    bgMode AS _UNSIGNED _BYTE
    attrs AS _UNSIGNED _BYTE
    fgColor AS _UNSIGNED LONG
    bgColor AS _UNSIGNED LONG
    autoWrap AS _BYTE
END TYPE

' Per-instance headless ANSI emulator state (owns zero QB64 image handles)
TYPE ANSIPrint
    isInitialized AS _BYTE

    ' Active grid dimensions and flat row-major cell storage
    cols AS LONG
    rows AS LONG
    _DYNAMIC cells(1 TO 1) AS ANSIPrint_Cell
    _DYNAMIC dirtyRows(1 TO 1) AS _BYTE

    ' Dynamic scrollback history (0 = unlimited; oldest rows evicted when exceeded)
    _DYNAMIC scrollCells(1 TO 1) AS ANSIPrint_Cell
    _DYNAMIC scrollOffsets(1 TO 1) AS _UNSIGNED LONG
    _DYNAMIC scrollLengths(1 TO 1) AS LONG
    scrollRowCount AS LONG
    scrollCellUsed AS _UNSIGNED LONG
    scrollbackLimit AS LONG

    ' Alternate screen buffer (?47 / ?1049)
    _DYNAMIC altCells(1 TO 1) AS ANSIPrint_Cell
    altCols AS LONG
    altRows AS LONG
    altActive AS _BYTE
    altSavedState AS __ANSIPrint_CursorState

    ' Dynamic horizontal tab stops (1 TO cols)
    _DYNAMIC tabStops(1 TO 1) AS _BYTE

    ' Cursor, scroll region, and active modes
    cursorCol AS LONG
    cursorRow AS LONG
    pendingWrap AS _BYTE
    scrollTop AS LONG
    scrollBottom AS LONG
    scrollEnabled AS _BYTE
    autoWrap AS _BYTE
    wrapMode AS _UNSIGNED _BYTE
    iceColors AS _BYTE
    musicEnabled AS _BYTE
    cursorVisible AS _BYTE
    cursorBlink AS _BYTE
    cursorShape AS _UNSIGNED _BYTE

    ' Active graphic rendition
    fgMode AS _UNSIGNED _BYTE
    bgMode AS _UNSIGNED _BYTE
    attrs AS _UNSIGNED _BYTE
    fgColor AS _UNSIGNED LONG
    bgColor AS _UNSIGNED LONG

    ' Blink animation state (500 ms cycle)
    blinkPhase AS _BYTE
    cursorBlinkOn AS _BYTE
    blinkTick AS _UNSIGNED _INTEGER64
    cursorDirty AS _BYTE

    ' Saved cursor states
    decState AS __ANSIPrint_CursorState
    scoCol AS LONG
    scoRow AS LONG
    scoPendingWrap AS _BYTE

    ' Side channels
    windowTitle AS STRING
    musicBuffer AS STRING
    responseBuffer AS STRING

    ' Parser state and dynamic CSI parameter storage
    parserState AS _UNSIGNED _BYTE
    argIndex AS LONG
    _DYNAMIC args(1 TO 1) AS LONG
    _DYNAMIC argIsSub(1 TO 1) AS _BYTE
    privatePrefix AS _UNSIGNED _BYTE
    intermediateByte AS _UNSIGNED _BYTE
    stringBuffer AS STRING
    stringKind AS _UNSIGNED _BYTE

    ' Renderer change tracking
    fullRedraw AS _BYTE
    lastViewLeft AS LONG
    lastViewTop AS LONG
    lastTargetImage AS LONG
    lastCursorDrawn AS _BYTE
    lastCursorCol AS LONG
    lastCursorRow AS LONG
END TYPE

''' @brief Initializes (or reinitializes) an emulator instance with the given cell grid dimensions.
''' @param emu ANSI emulator instance to initialize.
''' @param cols Grid width in character columns (clamped to >= 1).
''' @param rows Grid height in character rows (clamped to >= 1).
DECLARE SUB ANSIPrint_Create (emu AS ANSIPrint, cols AS LONG, rows AS LONG)

''' @brief Resets an emulator instance to defaults while preserving grid dimensions, musicEnabled, scrollEnabled, and scrollbackLimit.
''' @param emu ANSI emulator instance to reset.
DECLARE SUB ANSIPrint_Reset (emu AS ANSIPrint)

''' @brief Resizes an emulator instance's cell grid while preserving overlapping cells and scrollback history.
''' @param emu ANSI emulator instance to resize.
''' @param cols New grid width in character columns (clamped to >= 1).
''' @param rows New grid height in character rows (clamped to >= 1).
DECLARE SUB ANSIPrint_Resize (emu AS ANSIPrint, cols AS LONG, rows AS LONG)

''' @brief Clears the active screen grid to default cells and moves the cursor to (1, 1).
''' @param emu ANSI emulator instance to clear.
DECLARE SUB ANSIPrint_Clear (emu AS ANSIPrint)

''' @brief Enables or disables iCE colors (SGR 5/6 selects bright background instead of blinking text).
''' @param emu ANSI emulator instance to configure.
''' @param enabled _TRUE for iCE colors (default), _FALSE for blinking text.
DECLARE SUB ANSIPrint_SetIceColors (emu AS ANSIPrint, enabled AS _BYTE)

''' @brief Enables or disables ANSI Music (ESC[M...SO) playback and BEL audio for this instance.
''' @param emu ANSI emulator instance to configure.
''' @param enabled _TRUE to enable playback (default), _FALSE to keep silent while still capturing musicBuffer.
DECLARE SUB ANSIPrint_SetMusicEnabled (emu AS ANSIPrint, enabled AS _BYTE)

''' @brief Shows or hides the cursor when rendering.
''' @param emu ANSI emulator instance to configure.
''' @param isVisible _TRUE to show the cursor, _FALSE to hide it.
DECLARE SUB ANSIPrint_SetCursorVisible (emu AS ANSIPrint, isVisible AS _BYTE)

''' @brief Enables or disables cursor blinking when rendering.
''' @param emu ANSI emulator instance to configure.
''' @param enabled _TRUE for blinking cursor, _FALSE for steady cursor.
DECLARE SUB ANSIPrint_SetCursorBlink (emu AS ANSIPrint, enabled AS _BYTE)

''' @brief Enables or disables vertical scrolling when a linefeed reaches scrollBottom.
''' @param emu ANSI emulator instance to configure.
''' @param enabled _TRUE for standard scrolling (default), _FALSE to clamp at scrollBottom (ACiDView-style).
DECLARE SUB ANSIPrint_SetScrollEnabled (emu AS ANSIPrint, enabled AS _BYTE)

''' @brief Enables or disables automatic line wrapping at the right margin (DECAWM / ?7).
''' @param emu ANSI emulator instance to configure.
''' @param enabled _TRUE to wrap at the right margin (default), _FALSE to clamp at the last column.
DECLARE SUB ANSIPrint_SetAutoWrap (emu AS ANSIPrint, enabled AS _BYTE)

''' @brief Selects right-margin wrap semantics (DOS/ANSI.SYS-compatible AUTO vs. strict VT100 deferred).
''' @param emu ANSI emulator instance to configure.
''' @param mode ANSIPRINT_WRAP_AUTO (default) or ANSIPRINT_WRAP_VT100.
DECLARE SUB ANSIPrint_SetWrapMode (emu AS ANSIPrint, mode AS _UNSIGNED _BYTE)

''' @brief Sets the cursor shape used when rendering (DECSCUSR).
''' @param emu ANSI emulator instance to configure.
''' @param shape One of the ANSIPRINT_CURSOR_* constants (invalid values default to ANSIPRINT_CURSOR_DEFAULT).
DECLARE SUB ANSIPrint_SetCursorShape (emu AS ANSIPrint, shape AS _UNSIGNED _BYTE)

''' @brief Sets the maximum number of retained scrollback rows (0 = unlimited).
''' @param emu ANSI emulator instance to configure.
''' @param maxRows Maximum scrollback rows (<= 0 means unlimited).
DECLARE SUB ANSIPrint_SetScrollbackLimit (emu AS ANSIPrint, maxRows AS LONG)

''' @brief Feeds a single raw byte into the ANSI emulator state machine (non-blocking).
''' @param emu ANSI emulator instance.
''' @param ch Next byte from the ANSI stream.
''' @return _TRUE to continue streaming, or _FALSE once EOF (SUB / 0x1A) has been reached.
DECLARE FUNCTION ANSIPrint_WriteByte (emu AS ANSIPrint, ch AS _UNSIGNED _BYTE) AS _BYTE

''' @brief Feeds a raw byte string into the ANSI emulator state machine (non-blocking).
''' @param emu ANSI emulator instance.
''' @param text Raw ANSI stream bytes.
''' @return _TRUE if the entire string was consumed, or _FALSE if EOF (SUB / 0x1A) was reached.
DECLARE FUNCTION ANSIPrint_Write (emu AS ANSIPrint, text AS STRING) AS _BYTE

''' @brief Advances the 500 ms text and cursor blink timer and marks affected rows dirty on phase toggle.
''' @param emu ANSI emulator instance.
DECLARE SUB ANSIPrint_UpdateBlink (emu AS ANSIPrint)

''' @brief Renders dirty rows of the emulator's cell grid onto a SCREEN 0 or graphics image target.
''' @param emu ANSI emulator instance.
''' @param targetImage QB64-PE destination image handle (SCREEN 0 text image or 4/8/32bpp graphics image).
''' @param viewLeftCol 1-based leftmost grid column shown at the viewport's left edge.
''' @param viewTopRow 1-based topmost row shown at the viewport's top edge (<= 0 shows scrollback history).
DECLARE SUB ANSIPrint_Render (emu AS ANSIPrint, targetImage AS LONG, viewLeftCol AS LONG, viewTopRow AS LONG)

''' @brief Marks the entire viewport dirty so the next ANSIPrint_Render redraws all visible rows.
''' @param emu ANSI emulator instance.
DECLARE SUB ANSIPrint_Invalidate (emu AS ANSIPrint)

''' @brief Convenience helper that renders an ANSI string directly onto the current _DEST image.
''' @param ansiText Raw ANSI stream bytes to render.
DECLARE SUB ANSIPrint_Print (ansiText AS STRING)

''' @brief Returns the active grid width in columns.
''' @param emu ANSI emulator instance.
''' @return Grid width in columns.
DECLARE FUNCTION ANSIPrint_GetWidth (emu AS ANSIPrint) AS LONG

''' @brief Returns the active grid height in rows.
''' @param emu ANSI emulator instance.
''' @return Grid height in rows.
DECLARE FUNCTION ANSIPrint_GetHeight (emu AS ANSIPrint) AS LONG

''' @brief Returns the 1-based cursor column.
''' @param emu ANSI emulator instance.
''' @return 1-based cursor column.
DECLARE FUNCTION ANSIPrint_GetCursorColumn (emu AS ANSIPrint) AS LONG

''' @brief Returns the 1-based cursor row.
''' @param emu ANSI emulator instance.
''' @return 1-based cursor row.
DECLARE FUNCTION ANSIPrint_GetCursorRow (emu AS ANSIPrint) AS LONG

''' @brief Returns the number of rows currently stored in scrollback history.
''' @param emu ANSI emulator instance.
''' @return Scrollback row count.
DECLARE FUNCTION ANSIPrint_GetScrollbackCount (emu AS ANSIPrint) AS LONG

''' @brief Copies a cell from the active screen grid (returns default blank cell if out of range).
''' @param emu ANSI emulator instance.
''' @param col 1-based column.
''' @param row 1-based row.
''' @param cellOut Destination cell struct.
DECLARE SUB ANSIPrint_GetCell (emu AS ANSIPrint, col AS LONG, row AS LONG, cellOut AS ANSIPrint_Cell)

''' @brief Copies a cell from scrollback history (1 = oldest row, scrollCount = most recent evicted row).
''' @param emu ANSI emulator instance.
''' @param scrollRow 1-based scrollback row index.
''' @param col 1-based column.
''' @param cellOut Destination cell struct.
DECLARE SUB ANSIPrint_GetScrollbackCell (emu AS ANSIPrint, scrollRow AS LONG, col AS LONG, cellOut AS ANSIPrint_Cell)

''' @brief Returns the raw CP437 characters for a 1-based active grid row (fixed length = grid width).
''' @param emu ANSI emulator instance.
''' @param row 1-based row index.
''' @return Raw character bytes for that row, or empty string if out of range.
DECLARE FUNCTION ANSIPrint_GetRowText (emu AS ANSIPrint, row AS LONG) AS STRING

''' @brief Returns the latest window title set by OSC 0 or OSC 2.
''' @param emu ANSI emulator instance.
''' @return Window title string.
DECLARE FUNCTION ANSIPrint_GetWindowTitle (emu AS ANSIPrint) AS STRING

''' @brief Returns the raw payload captured from the most recent ANSI Music (ESC[M...SO) sequence.
''' @param emu ANSI emulator instance.
''' @return Raw ANSI Music payload string.
DECLARE FUNCTION ANSIPrint_GetMusicBuffer (emu AS ANSIPrint) AS STRING

''' @brief Returns and drains pending terminal responses (DSR/CPR, DA).
''' @param emu ANSI emulator instance.
''' @return Pending response bytes since the previous call.
DECLARE FUNCTION ANSIPrint_GetResponse (emu AS ANSIPrint) AS STRING

''' @brief Returns _TRUE if the emulator has unrendered dirty rows, a pending full redraw, or a dirty cursor.
''' @param emu ANSI emulator instance.
''' @return _TRUE when ANSIPrint_Render has work to draw, otherwise _FALSE.
DECLARE FUNCTION ANSIPrint_IsDirty (emu AS ANSIPrint) AS _BYTE

''' @brief Returns _TRUE if ANSI Music playback is enabled for this instance.
''' @param emu ANSI emulator instance.
''' @return Current musicEnabled setting.
DECLARE FUNCTION ANSIPrint_IsMusicEnabled (emu AS ANSIPrint) AS _BYTE

''' @brief Returns _TRUE if iCE colors mode is enabled for this instance.
''' @param emu ANSI emulator instance.
''' @return Current iceColors setting.
DECLARE FUNCTION ANSIPrint_IsIceColors (emu AS ANSIPrint) AS _BYTE

''' @brief Returns the canvas width in columns stored in a SAUCE record.
''' @param sauceData SAUCE structure read from an ANSI file.
''' @return Stored width in columns, or 80 if unspecified.
DECLARE FUNCTION ANSIPrint_GetSauceWidth (sauceData AS SAUCE) AS LONG

''' @brief Returns the canvas height in rows stored in a SAUCE record.
''' @param sauceData SAUCE structure read from an ANSI file.
''' @return Stored height in rows, or 25 if unspecified.
DECLARE FUNCTION ANSIPrint_GetSauceHeight (sauceData AS SAUCE) AS LONG

''' @brief Determines the recommended font height from a SAUCE record's TInfoS string.
''' @param sauceData SAUCE structure read from an ANSI file.
''' @return Font height in pixels (8, 14, or 16).
DECLARE FUNCTION ANSIPrint_GetSauceFontHeight (sauceData AS SAUCE) AS _UNSIGNED _BYTE

''' @brief Returns _TRUE if a SAUCE record's TFlags bit 0 requests non-blink (iCE colors) mode.
''' @param sauceData SAUCE structure read from an ANSI file.
''' @return _TRUE if iCE colors are requested, otherwise _FALSE.
DECLARE FUNCTION ANSIPrint_GetSauceIceColors (sauceData AS SAUCE) AS _BYTE
