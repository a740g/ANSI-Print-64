# API Documentation

ANSI Print 64 includes two reusable pure QB64-PE libraries in `source/`:

- [`source/ANSIPrint.bi`](../source/ANSIPrint.bi) — ANSI and ANSImation escape sequence emulator
- [`source/SAUCE.bi`](../source/SAUCE.bi) — SAUCE metadata reader/writer

## Integration

Copy the required files from `source/` into your project:

- `ANSIPrint.bi` depends on `SAUCE.bi`.
- `SAUCE.bi` depends on `String.bi` and `Asc.bi` (include `Asc.bm` and `String.bm` in your main `.bas` file; see [`source/ANSIPrint64.bas`](../source/ANSIPrint64.bas)).

> **Note:** The emulator is designed for 32bpp graphics modes (`_NEWIMAGE(..., 32)`). Some sequences and features (such as embedded ANSI music) are not implemented yet.

## ANSIPrint API (`source/ANSIPrint.bi`)

```qb64
' Top-level convenience API
SUB ANSI_Print (sANSI AS STRING)

' Emulator control and streaming API
SUB ANSI_InitializeEmulator
SUB ANSI_ResetEmulator
SUB ANSI_SetEmulationSpeed (nCPS AS LONG)
FUNCTION ANSI_PrintCharacter%% (ch AS _UNSIGNED _BYTE)
FUNCTION ANSI_PrintString%% (s AS STRING)

' Canvas helpers
SUB ANSI_SetTextCanvasColor (c AS _UNSIGNED LONG, isBackground AS LONG, isLegacy AS LONG)
FUNCTION ANSI_GetTextCanvasWidth&
FUNCTION ANSI_GetTextCanvasHeight&
SUB ANSI_ClearTextCanvasArea (l AS LONG, t AS LONG, r AS LONG, b AS LONG)

' SAUCE canvas helpers
FUNCTION ANSI_GetFontHeight~%% (sauce AS SAUCEType)
FUNCTION ANSI_GetWidth& (sauce AS SAUCEType)
FUNCTION ANSI_GetHeight& (sauce AS SAUCEType)
```

## SAUCE API (`source/SAUCE.bi`)

```qb64
' Record detection, initialization, and I/O
FUNCTION SAUCE_IsPresent%% (buffer AS STRING)
SUB SAUCE_Initialize (sauce AS SAUCEType)
SUB SAUCE_Read (buffer AS STRING, sauce AS SAUCEType)
SUB SAUCE_Write (sauce AS SAUCEType, buffer AS STRING)
SUB SAUCE_Remove (buffer AS STRING)

' Metadata getters and setters
FUNCTION SAUCE_GetVersion~% (sauce AS SAUCEType)
FUNCTION SAUCE_GetTitle$ (sauce AS SAUCEType)
SUB SAUCE_SetTitle (sauce AS SAUCEType, caption AS STRING)
FUNCTION SAUCE_GetAuthor$ (sauce AS SAUCEType)
SUB SAUCE_SetAuthor (sauce AS SAUCEType, author AS STRING)
FUNCTION SAUCE_GetGroup$ (sauce AS SAUCEType)
SUB SAUCE_SetGroup (sauce AS SAUCEType, group AS STRING)
FUNCTION SAUCE_GetDate$ (sauce AS SAUCEType)
SUB SAUCE_SetDate (sauce AS SAUCEType, dateString AS STRING)
FUNCTION SAUCE_GetFileSize~& (sauce AS SAUCEType)
FUNCTION SAUCE_GetDataType~& (sauce AS SAUCEType)
SUB SAUCE_SetDataType (sauce AS SAUCEType, dataType AS _UNSIGNED LONG)
FUNCTION SAUCE_GetFileType~& (sauce AS SAUCEType)
SUB SAUCE_SetFileType (sauce AS SAUCEType, fileType AS _UNSIGNED LONG)
FUNCTION SAUCE_GetTypeInfoLong1~& (sauce AS SAUCEType) ' 2, 3, 4 also available
SUB SAUCE_SetTypeInfoLong1 (sauce AS SAUCEType, typeInfo AS _UNSIGNED LONG) ' 2, 3, 4 also available
FUNCTION SAUCE_GetCommentLines~%% (sauce AS SAUCEType)
FUNCTION SAUCE_GetTypeFlags~%% (sauce AS SAUCEType)
SUB SAUCE_SetTypeFlags (sauce AS SAUCEType, typeFlags AS _UNSIGNED _BYTE)
FUNCTION SAUCE_GetTypeInfoString$ (sauce AS SAUCEType)
SUB SAUCE_SetTypeInfoString (sauce AS SAUCEType, typeInfo AS STRING)
FUNCTION SAUCE_GetComment$ (sauce AS SAUCEType, commentLine AS _UNSIGNED _BYTE)
SUB SAUCE_SetComment (sauce AS SAUCEType, commentLine AS _UNSIGNED _BYTE, comment AS STRING)
```

`SAUCE_DATATYPE_*` and `SAUCE_FILETYPE_*` constants are also defined in `source/SAUCE.bi`.
