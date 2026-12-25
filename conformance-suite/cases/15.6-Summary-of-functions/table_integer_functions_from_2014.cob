*>--- conformance-case
*> id: table_integer_functions_from_2014
*> rules: [2014-RV-15.6-T22.38, RV-15.6-T21.42, 2014-RV-15.6-T22.79,
*>    RV-15.6-T21.86]
*> accept: {from: 2014}
*> source-format: free
*>---
*> Table 21 of §2023:15.6 and table 22 of §2014:15.6: each function has
*> "Int" in the 'type' column, which "defines the type of the function".
*> FACTORIAL takes an integer, and "A numeric function shall not be
*> specified where an integer operand is required" (§2023:8.4.3.2.3 SR11,
*> §2014:8.4.2.2.2 SR11), so a compiler that types the function numeric
*> refuses the program.
*> January 4, 1601 is integer date 4, and 4! = 24. In "20051314" the "3" at
*> position 6 is the first character in error (§2023:15.92.4 RV1, its
*> NOTE), and 6! = 720.
IDENTIFICATION DIVISION.
PROGRAM-ID. TABINT14.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D8 PIC X(8) VALUE "16010104".
01 D9 PIC X(8) VALUE "20051314".
01 E PIC ZZZZZ9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION FACTORIAL(
        FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDD" D8)) TO E
    DISPLAY "INTEGER-OF-FORMATTED-DATE=" E
    MOVE FUNCTION FACTORIAL(
        FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD" D9)) TO E
    DISPLAY "TEST-FORMATTED-DATETIME  =" E
    STOP RUN.
