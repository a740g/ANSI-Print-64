'-----------------------------------------------------------------------------------------------------------------------
' Program arguments parsing library
' Copyright (c) 2026 Samuel Gomes
'-----------------------------------------------------------------------------------------------------------------------

$INCLUDEONCE

''' @brief Returns the argument name at argIndex if valid and present in allowedList.
''' @param allowedList A pipe-separated list of allowed argument names (e.g., "w|width|h|height").
''' @param argIndex The 1-based index of the argument to retrieve.
''' @return The argument name if valid and allowed; otherwise, the raw argument or an empty string if out of range.
DECLARE FUNCTION Args_GetArgumentName (allowedList AS STRING, argIndex AS LONG) AS STRING

''' @brief Returns the index of the argument with the specified name.
''' @param argName The name of the argument to search for.
''' @return The 1-based index of the argument if found; otherwise, -1.
DECLARE FUNCTION Args_GetArgumentIndex (argName AS STRING) AS LONG
