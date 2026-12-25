'-----------------------------------------------------------------------------------------------------------------------
' QB64-PE SAUCE Library
' Copyright (c) 2026 Samuel Gomes
'
' See https://github.com/radman1/sauce
'-----------------------------------------------------------------------------------------------------------------------

$INCLUDEONCE

CONST SAUCE_DATATYPE_NONE~%% = 0~%%
CONST SAUCE_DATATYPE_CHARACTER~%% = 1~%%
CONST SAUCE_DATATYPE_BITMAP~%% = 2~%%
CONST SAUCE_DATATYPE_VECTOR~%% = 3~%%
CONST SAUCE_DATATYPE_AUDIO~%% = 4~%%
CONST SAUCE_DATATYPE_BINARYTEXT~%% = 5~%%
CONST SAUCE_DATATYPE_XBIN~%% = 6~%%
CONST SAUCE_DATATYPE_ARCHIVE~%% = 7~%%
CONST SAUCE_DATATYPE_EXECUTABLE~%% = 8~%%

CONST SAUCE_FILETYPE_NONE_UNDEFINED~%% = 0~%%
CONST SAUCE_FILETYPE_CHARACTER_ASCII~%% = 0~%%
CONST SAUCE_FILETYPE_CHARACTER_ANSI~%% = 1~%%
CONST SAUCE_FILETYPE_CHARACTER_ANSIMATION~%% = 2~%%
CONST SAUCE_FILETYPE_CHARACTER_RIPSCRIPT~%% = 3~%%
CONST SAUCE_FILETYPE_CHARACTER_PCBOARD~%% = 4~%%
CONST SAUCE_FILETYPE_CHARACTER_AVATAR~%% = 5~%%
CONST SAUCE_FILETYPE_CHARACTER_HTML~%% = 6~%%
CONST SAUCE_FILETYPE_CHARACTER_SOURCE~%% = 7~%%
CONST SAUCE_FILETYPE_CHARACTER_TUNDRADRAW~%% = 8~%%
CONST SAUCE_FILETYPE_BITMAP_GIF~%% = 0~%%
CONST SAUCE_FILETYPE_BITMAP_PCX~%% = 1~%%
CONST SAUCE_FILETYPE_BITMAP_LBMIFF~%% = 2~%%
CONST SAUCE_FILETYPE_BITMAP_TGA~%% = 3~%%
CONST SAUCE_FILETYPE_BITMAP_FLI~%% = 4~%%
CONST SAUCE_FILETYPE_BITMAP_FLC~%% = 5~%%
CONST SAUCE_FILETYPE_BITMAP_BMP~%% = 6~%%
CONST SAUCE_FILETYPE_BITMAP_GL~%% = 7~%%
CONST SAUCE_FILETYPE_BITMAP_DL~%% = 8~%%
CONST SAUCE_FILETYPE_BITMAP_WPG~%% = 9~%%
CONST SAUCE_FILETYPE_BITMAP_PNG~%% = 10~%%
CONST SAUCE_FILETYPE_BITMAP_JPEG~%% = 11~%%
CONST SAUCE_FILETYPE_BITMAP_MPG~%% = 12~%%
CONST SAUCE_FILETYPE_BITMAP_AVI~%% = 13~%%
CONST SAUCE_FILETYPE_VECTOR_DXF~%% = 0~%%
CONST SAUCE_FILETYPE_VECTOR_DWG~%% = 1~%%
CONST SAUCE_FILETYPE_VECTOR_WPG~%% = 2~%%
CONST SAUCE_FILETYPE_VECTOR_3DS~%% = 3~%%
CONST SAUCE_FILETYPE_AUDIO_MOD~%% = 0~%%
CONST SAUCE_FILETYPE_AUDIO_669~%% = 1~%%
CONST SAUCE_FILETYPE_AUDIO_STM~%% = 2~%%
CONST SAUCE_FILETYPE_AUDIO_S3M~%% = 3~%%
CONST SAUCE_FILETYPE_AUDIO_MTM~%% = 4~%%
CONST SAUCE_FILETYPE_AUDIO_FAR~%% = 5~%%
CONST SAUCE_FILETYPE_AUDIO_ULT~%% = 6~%%
CONST SAUCE_FILETYPE_AUDIO_AMF~%% = 7~%%
CONST SAUCE_FILETYPE_AUDIO_DMF~%% = 8~%%
CONST SAUCE_FILETYPE_AUDIO_OKT~%% = 9~%%
CONST SAUCE_FILETYPE_AUDIO_ROL~%% = 10~%%
CONST SAUCE_FILETYPE_AUDIO_CMF~%% = 11~%%
CONST SAUCE_FILETYPE_AUDIO_MID~%% = 12~%%
CONST SAUCE_FILETYPE_AUDIO_SADT~%% = 13~%%
CONST SAUCE_FILETYPE_AUDIO_VOC~%% = 14~%%
CONST SAUCE_FILETYPE_AUDIO_WAV~%% = 15~%%
CONST SAUCE_FILETYPE_AUDIO_SMP8~%% = 16~%%
CONST SAUCE_FILETYPE_AUDIO_SMP8S~%% = 17~%%
CONST SAUCE_FILETYPE_AUDIO_SMP16~%% = 18~%%
CONST SAUCE_FILETYPE_AUDIO_SMP16S~%% = 19~%%
CONST SAUCE_FILETYPE_AUDIO_PATCH8~%% = 20~%%
CONST SAUCE_FILETYPE_AUDIO_PATCH16~%% = 21~%%
CONST SAUCE_FILETYPE_AUDIO_XM~%% = 22~%%
CONST SAUCE_FILETYPE_AUDIO_HSC~%% = 23~%%
CONST SAUCE_FILETYPE_AUDIO_IT~%% = 24~%%
CONST SAUCE_FILETYPE_XBIN~%% = 0~%%
CONST SAUCE_FILETYPE_ARCHIVE_ZIP~%% = 0~%%
CONST SAUCE_FILETYPE_ARCHIVE_ARJ~%% = 1~%%
CONST SAUCE_FILETYPE_ARCHIVE_LZH~%% = 2~%%
CONST SAUCE_FILETYPE_ARCHIVE_ARC~%% = 3~%%
CONST SAUCE_FILETYPE_ARCHIVE_TAR~%% = 4~%%
CONST SAUCE_FILETYPE_ARCHIVE_ZOO~%% = 5~%%
CONST SAUCE_FILETYPE_ARCHIVE_RAR~%% = 6~%%
CONST SAUCE_FILETYPE_ARCHIVE_UC2~%% = 7~%%
CONST SAUCE_FILETYPE_ARCHIVE_PAK~%% = 8~%%
CONST SAUCE_FILETYPE_ARCHIVE_SQZ~%% = 9~%%
CONST SAUCE_FILETYPE_EXECUTABLE_BINARY~%% = 0~%%
CONST SAUCE_FILETYPE_EXECUTABLE_SCRIPT~%% = SAUCE_FILETYPE_CHARACTER_SOURCE

' ANSiFlags (TFlags) bit masks for Character ASCII/ANSI/ANSImation and BinaryText
CONST SAUCE_ANSIFLAG_NONBLINK~%% = 1~%%
CONST SAUCE_ANSIFLAG_LS_MASK~%% = 6~%%
CONST SAUCE_ANSIFLAG_LS_LEGACY~%% = 0~%%
CONST SAUCE_ANSIFLAG_LS_8PX~%% = 2~%%
CONST SAUCE_ANSIFLAG_LS_9PX~%% = 4~%%
CONST SAUCE_ANSIFLAG_AR_MASK~%% = 24~%%
CONST SAUCE_ANSIFLAG_AR_LEGACY~%% = 0~%%
CONST SAUCE_ANSIFLAG_AR_STRETCH~%% = 8~%%
CONST SAUCE_ANSIFLAG_AR_SQUARE~%% = 16~%%

' Fixed 128-byte SAUCE binary record layout used internally
TYPE __SAUCE_Record
    id AS STRING * 5
    recordVersion AS STRING * 2
    caption AS STRING * 35
    author AS STRING * 20
    groupName AS STRING * 20
    recordDate AS STRING * 8
    fileSize AS _UNSIGNED LONG
    dataType AS _UNSIGNED _BYTE
    fileType AS _UNSIGNED _BYTE
    typeInfo1 AS _UNSIGNED INTEGER
    typeInfo2 AS _UNSIGNED INTEGER
    typeInfo3 AS _UNSIGNED INTEGER
    typeInfo4 AS _UNSIGNED INTEGER
    commentLines AS _UNSIGNED _BYTE
    typeFlags AS _UNSIGNED _BYTE
    typeInfoText AS STRING * 22
END TYPE

' Public SAUCE container including optional comment lines
TYPE SAUCE
    record AS __SAUCE_Record
    comments AS STRING
END TYPE

''' @brief Detects whether a memory buffer ends with a SAUCE record.
''' @param buffer Raw file contents.
''' @return _TRUE if a SAUCE record is present, otherwise _FALSE.
DECLARE FUNCTION SAUCE_IsPresent (buffer AS STRING) AS _BYTE

''' @brief Removes an existing SAUCE record (and optional comment block and preceding SUB byte) from a buffer.
''' @param buffer Raw file contents; modified in place if a SAUCE record is found.
DECLARE SUB SAUCE_Remove (buffer AS STRING)

''' @brief Initializes a SAUCE structure with version "00", default values, and the current date.
''' @param sauceData SAUCE structure to reset and initialize.
DECLARE SUB SAUCE_Initialize (sauceData AS SAUCE)

''' @brief Reads a SAUCE record and optional comments from a memory buffer.
''' @param buffer Raw file contents.
''' @param sauceData Output SAUCE structure; initialized to defaults if no record exists.
''' @return _TRUE if a SAUCE record was found and read, otherwise _FALSE.
DECLARE FUNCTION SAUCE_Read (buffer AS STRING, sauceData AS SAUCE) AS _BYTE

''' @brief Attaches a SAUCE record (and optional comments) to a memory buffer.
''' @param sauceData SAUCE structure to serialize; initialized if needed and its fileSize/commentLines are synced.
''' @param buffer Raw file contents; existing SAUCE metadata is replaced.
DECLARE SUB SAUCE_Write (sauceData AS SAUCE, buffer AS STRING)

''' @brief Returns the 2-character ASCII SAUCE record version field (normally "00").
''' @param sauceData SAUCE structure to query.
''' @return The 2-byte version string, or empty string if uninitialized.
DECLARE FUNCTION SAUCE_GetVersion (sauceData AS SAUCE) AS STRING

''' @brief Returns the SAUCE title field, trimmed of trailing spaces and any embedded NUL suffix.
''' @param sauceData SAUCE structure to query.
''' @return The title string, or empty string if uninitialized.
DECLARE FUNCTION SAUCE_GetTitle (sauceData AS SAUCE) AS STRING

''' @brief Sets the SAUCE title field.
''' @param sauceData SAUCE structure to modify; initialized if needed.
''' @param caption Title text (truncated or space-padded to 35 bytes).
DECLARE SUB SAUCE_SetTitle (sauceData AS SAUCE, caption AS STRING)

''' @brief Returns the SAUCE author field, trimmed of trailing spaces and any embedded NUL suffix.
''' @param sauceData SAUCE structure to query.
''' @return The author string, or empty string if uninitialized.
DECLARE FUNCTION SAUCE_GetAuthor (sauceData AS SAUCE) AS STRING

''' @brief Sets the SAUCE author field.
''' @param sauceData SAUCE structure to modify; initialized if needed.
''' @param author Author text (truncated or space-padded to 20 bytes).
DECLARE SUB SAUCE_SetAuthor (sauceData AS SAUCE, author AS STRING)

''' @brief Returns the SAUCE group field, trimmed of trailing spaces and any embedded NUL suffix.
''' @param sauceData SAUCE structure to query.
''' @return The group string, or empty string if uninitialized.
DECLARE FUNCTION SAUCE_GetGroup (sauceData AS SAUCE) AS STRING

''' @brief Sets the SAUCE group field.
''' @param sauceData SAUCE structure to modify; initialized if needed.
''' @param groupName Group text (truncated or space-padded to 20 bytes).
DECLARE SUB SAUCE_SetGroup (sauceData AS SAUCE, groupName AS STRING)

''' @brief Returns the SAUCE date field in CCYYMMDD format.
''' @param sauceData SAUCE structure to query.
''' @return The 8-character CCYYMMDD date string, or empty string if uninitialized.
DECLARE FUNCTION SAUCE_GetDate (sauceData AS SAUCE) AS STRING

''' @brief Sets the SAUCE date field in CCYYMMDD format.
''' @param sauceData SAUCE structure to modify; initialized if needed.
''' @param dateText Exactly 8 ASCII digits in CCYYMMDD format (month 01-12, day 01-31).
DECLARE SUB SAUCE_SetDate (sauceData AS SAUCE, dateText AS STRING)

''' @brief Returns the original file size excluding SAUCE metadata.
''' @param sauceData SAUCE structure to query.
''' @return The stored file size in bytes, or 0 if uninitialized.
DECLARE FUNCTION SAUCE_GetFileSize (sauceData AS SAUCE) AS _UNSIGNED LONG

''' @brief Returns the SAUCE data type code.
''' @param sauceData SAUCE structure to query.
''' @return One of the SAUCE_DATATYPE_* values, or 0 if uninitialized.
DECLARE FUNCTION SAUCE_GetDataType (sauceData AS SAUCE) AS _UNSIGNED _BYTE

''' @brief Sets the SAUCE data type code.
''' @param sauceData SAUCE structure to modify; initialized if needed.
''' @param dataType One of the SAUCE_DATATYPE_* values.
DECLARE SUB SAUCE_SetDataType (sauceData AS SAUCE, dataType AS _UNSIGNED _BYTE)

''' @brief Returns the SAUCE file type code.
''' @param sauceData SAUCE structure to query.
''' @return One of the SAUCE_FILETYPE_* values for the record's data type, or 0 if uninitialized.
DECLARE FUNCTION SAUCE_GetFileType (sauceData AS SAUCE) AS _UNSIGNED _BYTE

''' @brief Sets the SAUCE file type code.
''' @param sauceData SAUCE structure to modify; initialized if needed.
''' @param fileType One of the SAUCE_FILETYPE_* values for the record's data type.
DECLARE SUB SAUCE_SetFileType (sauceData AS SAUCE, fileType AS _UNSIGNED _BYTE)

''' @brief Returns the SAUCE TInfo1 field.
''' @param sauceData SAUCE structure to query.
''' @return The 16-bit TInfo1 value, or 0 if uninitialized.
DECLARE FUNCTION SAUCE_GetTypeInfo1 (sauceData AS SAUCE) AS _UNSIGNED INTEGER

''' @brief Sets the SAUCE TInfo1 field.
''' @param sauceData SAUCE structure to modify; initialized if needed.
''' @param typeInfo The 16-bit TInfo1 value.
DECLARE SUB SAUCE_SetTypeInfo1 (sauceData AS SAUCE, typeInfo AS _UNSIGNED INTEGER)

''' @brief Returns the SAUCE TInfo2 field.
''' @param sauceData SAUCE structure to query.
''' @return The 16-bit TInfo2 value, or 0 if uninitialized.
DECLARE FUNCTION SAUCE_GetTypeInfo2 (sauceData AS SAUCE) AS _UNSIGNED INTEGER

''' @brief Sets the SAUCE TInfo2 field.
''' @param sauceData SAUCE structure to modify; initialized if needed.
''' @param typeInfo The 16-bit TInfo2 value.
DECLARE SUB SAUCE_SetTypeInfo2 (sauceData AS SAUCE, typeInfo AS _UNSIGNED INTEGER)

''' @brief Returns the SAUCE TInfo3 field.
''' @param sauceData SAUCE structure to query.
''' @return The 16-bit TInfo3 value, or 0 if uninitialized.
DECLARE FUNCTION SAUCE_GetTypeInfo3 (sauceData AS SAUCE) AS _UNSIGNED INTEGER

''' @brief Sets the SAUCE TInfo3 field.
''' @param sauceData SAUCE structure to modify; initialized if needed.
''' @param typeInfo The 16-bit TInfo3 value.
DECLARE SUB SAUCE_SetTypeInfo3 (sauceData AS SAUCE, typeInfo AS _UNSIGNED INTEGER)

''' @brief Returns the SAUCE TInfo4 field.
''' @param sauceData SAUCE structure to query.
''' @return The 16-bit TInfo4 value, or 0 if uninitialized.
DECLARE FUNCTION SAUCE_GetTypeInfo4 (sauceData AS SAUCE) AS _UNSIGNED INTEGER

''' @brief Sets the SAUCE TInfo4 field.
''' @param sauceData SAUCE structure to modify; initialized if needed.
''' @param typeInfo The 16-bit TInfo4 value.
DECLARE SUB SAUCE_SetTypeInfo4 (sauceData AS SAUCE, typeInfo AS _UNSIGNED INTEGER)

''' @brief Returns the number of comment lines stored in the SAUCE record.
''' @param sauceData SAUCE structure to query.
''' @return Number of 64-byte comment lines (0 to 255), or 0 if uninitialized.
DECLARE FUNCTION SAUCE_GetCommentLines (sauceData AS SAUCE) AS _UNSIGNED _BYTE

''' @brief Returns the SAUCE type flags byte (see SAUCE_ANSIFLAG_* for text/ANSI/BinaryText).
''' @param sauceData SAUCE structure to query.
''' @return The TFlags byte, or 0 if uninitialized.
DECLARE FUNCTION SAUCE_GetTypeFlags (sauceData AS SAUCE) AS _UNSIGNED _BYTE

''' @brief Sets the SAUCE type flags byte (see SAUCE_ANSIFLAG_* for text/ANSI/BinaryText).
''' @param sauceData SAUCE structure to modify; initialized if needed.
''' @param typeFlags The TFlags byte.
DECLARE SUB SAUCE_SetTypeFlags (sauceData AS SAUCE, typeFlags AS _UNSIGNED _BYTE)

''' @brief Returns the SAUCE TInfoS ZString field, trimmed of NUL and any legacy trailing spaces.
''' @param sauceData SAUCE structure to query.
''' @return The TInfoS string, or empty string if uninitialized.
DECLARE FUNCTION SAUCE_GetTypeInfoString (sauceData AS SAUCE) AS STRING

''' @brief Sets the SAUCE TInfoS ZString field (up to 22 bytes, NUL-padded to 22 bytes).
''' @param sauceData SAUCE structure to modify; initialized if needed.
''' @param typeInfo Type info string (truncated to 22 bytes and padded with binary zeros).
DECLARE SUB SAUCE_SetTypeInfoString (sauceData AS SAUCE, typeInfo AS STRING)

''' @brief Returns a single SAUCE comment line, trimmed of trailing spaces and any embedded NUL suffix.
''' @param sauceData SAUCE structure to query.
''' @param commentLine 1-based comment line index (1 to commentLines).
''' @return The trimmed comment line string, or empty string if uninitialized or out of range.
DECLARE FUNCTION SAUCE_GetComment (sauceData AS SAUCE, commentLine AS _UNSIGNED _BYTE) AS STRING

''' @brief Sets a single 64-byte SAUCE comment line, growing storage as needed.
''' @param sauceData SAUCE structure to modify; initialized if needed.
''' @param commentLine 1-based comment line index (1 to 255).
''' @param comment Comment text (truncated or space-padded to 64 bytes).
DECLARE SUB SAUCE_SetComment (sauceData AS SAUCE, commentLine AS _UNSIGNED _BYTE, comment AS STRING)

''' @brief Removes all comment lines from a SAUCE structure.
''' @param sauceData SAUCE structure to modify; initialized if needed.
DECLARE SUB SAUCE_ClearComments (sauceData AS SAUCE)
