# API Documentation

ANSI Print 64 includes two reusable pure QB64-PE libraries in `source/`:

- [`source/ANSIPrint.bi`](../source/ANSIPrint.bi) / [`source/ANSIPrint.bm`](../source/ANSIPrint.bm) — ANSI and ANSImation escape sequence emulator
- [`source/SAUCE.bi`](../source/SAUCE.bi) / [`source/SAUCE.bm`](../source/SAUCE.bm) — SAUCE metadata reader/writer

## Integration

Copy the required `.bi` and `.bm` files from `source/` into your project:

- `ANSIPrint.bi` / `ANSIPrint.bm` depend on `SAUCE.bi` and `Asc.bi`.
- `SAUCE.bi` / `SAUCE.bm` depend on `Asc.bi` and `String.bi`.
- Include the `.bi` headers before declarations/types that reference them, and include the `.bm` implementation files (`ANSIPrint.bm`, `Asc.bm`, `SAUCE.bm`, `String.bm`) in alphabetical order in your main `.bas` file before the entry-point call. See [`source/ANSIPrint64.bas`](../source/ANSIPrint64.bas).

> **Note:** The emulator is designed for 32bpp graphics modes (`_NEWIMAGE(..., 32)`). Some sequences and features (such as embedded ANSI music) are not implemented yet.

## ANSIPrint API (`source/ANSIPrint.bi`)

Primary type: `ANSIPrint` (per-instance emulator state, including parser state, color values and modes for legacy 16-color / 256-color / 24-bit RGB, attributes, `autoWrap` state, saved cursor positions, playback speed, `musicBuffer`, and a dynamically growing CSI argument array via `$UNSTABLE:TYPEFIELDS`). Multiple independent instances can be initialized and streamed concurrently; the 256-entry ANSI palette lookup table is shared and initialized once on demand.

```qb64
' Top-level convenience API (uses a temporary local ANSIPrint instance)
SUB ANSIPrint_Print (ansiText AS STRING)

' Per-instance emulator control and streaming API
SUB ANSIPrint_InitializeEmulator (emu AS ANSIPrint)
SUB ANSIPrint_ResetEmulator (emu AS ANSIPrint)
SUB ANSIPrint_SetEmulationSpeed (emu AS ANSIPrint, charsPerSecond AS LONG)
FUNCTION ANSIPrint_PrintCharacter (emu AS ANSIPrint, ch AS _UNSIGNED _BYTE) AS _BYTE
FUNCTION ANSIPrint_PrintString (emu AS ANSIPrint, text AS STRING) AS _BYTE

' Canvas helpers
SUB ANSIPrint_SetTextCanvasColor (colorValue AS _UNSIGNED LONG, isBackground AS _BYTE, isLegacy AS _BYTE)
FUNCTION ANSIPrint_GetTextCanvasWidth () AS LONG
FUNCTION ANSIPrint_GetTextCanvasHeight () AS LONG
SUB ANSIPrint_ClearTextCanvasArea (leftCol AS LONG, topRow AS LONG, rightCol AS LONG, bottomRow AS LONG)

' SAUCE canvas helpers
FUNCTION ANSIPrint_GetFontHeight (sauceData AS SAUCE) AS _UNSIGNED _BYTE
FUNCTION ANSIPrint_GetWidth (sauceData AS SAUCE) AS LONG
FUNCTION ANSIPrint_GetHeight (sauceData AS SAUCE) AS LONG
```

- `ANSIPrint_ClearTextCanvasArea` fills using the active background color and clamps coordinates to the canvas bounds.
- `ESC[M` (without numeric parameters) consumes ANSI Music payloads up to `SO` (`CHR$(14)`) into `emu.musicBuffer` without throwing an error.
- `ESC[?7h` / `ESC[?7l` toggle `emu.autoWrap`, and `ESC[#X` erases characters in place.
- Call `ANSIPrint_InitializeEmulator` or `ANSIPrint_ResetEmulator` on each `ANSIPrint` instance before calling `ANSIPrint_PrintCharacter` or `ANSIPrint_PrintString`.

## SAUCE API (`source/SAUCE.bi`)

Primary type: `SAUCE` (contains internal fixed 128-byte `record AS __SAUCE_Record` and `comments AS STRING`). The library uses no global mutable state, so multiple independent `SAUCE` instances can be used concurrently.

```qb64
' Record detection, initialization, and I/O
FUNCTION SAUCE_IsPresent (buffer AS STRING) AS _BYTE
SUB SAUCE_Initialize (sauceData AS SAUCE)
SUB SAUCE_Read (buffer AS STRING, sauceData AS SAUCE)
SUB SAUCE_Write (sauceData AS SAUCE, buffer AS STRING)
SUB SAUCE_Remove (buffer AS STRING)

' Metadata getters and setters
FUNCTION SAUCE_GetVersion (sauceData AS SAUCE) AS _UNSIGNED INTEGER
FUNCTION SAUCE_GetTitle (sauceData AS SAUCE) AS STRING
SUB SAUCE_SetTitle (sauceData AS SAUCE, caption AS STRING)
FUNCTION SAUCE_GetAuthor (sauceData AS SAUCE) AS STRING
SUB SAUCE_SetAuthor (sauceData AS SAUCE, author AS STRING)
FUNCTION SAUCE_GetGroup (sauceData AS SAUCE) AS STRING
SUB SAUCE_SetGroup (sauceData AS SAUCE, groupName AS STRING)
FUNCTION SAUCE_GetDate (sauceData AS SAUCE) AS STRING
SUB SAUCE_SetDate (sauceData AS SAUCE, dateText AS STRING)
FUNCTION SAUCE_GetFileSize (sauceData AS SAUCE) AS _UNSIGNED LONG
FUNCTION SAUCE_GetDataType (sauceData AS SAUCE) AS _UNSIGNED _BYTE
SUB SAUCE_SetDataType (sauceData AS SAUCE, dataType AS _UNSIGNED _BYTE)
FUNCTION SAUCE_GetFileType (sauceData AS SAUCE) AS _UNSIGNED _BYTE
SUB SAUCE_SetFileType (sauceData AS SAUCE, fileType AS _UNSIGNED _BYTE)
FUNCTION SAUCE_GetTypeInfo1 (sauceData AS SAUCE) AS _UNSIGNED INTEGER ' 2, 3, 4 also available
SUB SAUCE_SetTypeInfo1 (sauceData AS SAUCE, typeInfo AS _UNSIGNED INTEGER) ' 2, 3, 4 also available
FUNCTION SAUCE_GetCommentLines (sauceData AS SAUCE) AS _UNSIGNED _BYTE
FUNCTION SAUCE_GetTypeFlags (sauceData AS SAUCE) AS _UNSIGNED _BYTE
SUB SAUCE_SetTypeFlags (sauceData AS SAUCE, typeFlags AS _UNSIGNED _BYTE)
FUNCTION SAUCE_GetTypeInfoString (sauceData AS SAUCE) AS STRING
SUB SAUCE_SetTypeInfoString (sauceData AS SAUCE, typeInfo AS STRING)
FUNCTION SAUCE_GetComment (sauceData AS SAUCE, commentLine AS _UNSIGNED _BYTE) AS STRING
SUB SAUCE_SetComment (sauceData AS SAUCE, commentLine AS _UNSIGNED _BYTE, comment AS STRING)
```

`SAUCE_DATATYPE_*` and `SAUCE_FILETYPE_*` constants (`_UNSIGNED _BYTE`) are also defined in `source/SAUCE.bi`.
