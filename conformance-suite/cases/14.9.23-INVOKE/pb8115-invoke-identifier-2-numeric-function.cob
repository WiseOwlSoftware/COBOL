*>--- conformance-case
*> id: pb8115-invoke-identifier-2-numeric-function
*> rules: [SR-14.9.23.3-8, 2002-SR-14.8.22.2-8, 2014-SR-14.9.22.2-8]
*> source-format: free
*>---
*> "Identifier-2 shall reference an alphanumeric or national data item." (§2023:14.9.23.3 SR8; §2014:14.9.22.2 SR8;
*> §2002:14.8.22.2 SR8) LENGTH is an integer function: its value is of category numeric (§2023:15.2).
*> The control is pb8115_invoke_identifier_2_function_identifier.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8115IN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 U USAGE OBJECT REFERENCE.
01 L PIC X(5).
PROCEDURE DIVISION.
MAIN-P.
    INVOKE U FUNCTION LENGTH(L)
    STOP RUN.
END PROGRAM PB8115IN.
