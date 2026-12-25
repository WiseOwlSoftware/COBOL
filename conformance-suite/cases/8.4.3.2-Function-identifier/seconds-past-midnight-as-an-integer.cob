*>--- conformance-case
*> id: seconds-past-midnight-as-an-integer
*> rules: [SR-8.4.3.2.3-11, 2014-SR-8.4.2.2.2-11, RV-15.80.1-p2, 2014-RV-15.75-p2, 2014-RV-15.6-T22.69, RV-15.6-T21.74]
*> flag: {kind: syntax, at: {from: 2014}, why: "The type of the function is numeric, and SR11 of the function-identifier refuses a numeric function where an integer is required"}
*> control: integer_functions_where_an_integer_is_required
*> source-format: free
*>---
*> An argument of MOD is an integer, where a numeric function is not
*> allowed. SECONDS-PAST-MIDNIGHT is one (§2023:8.4.3.2.3 SR11). The
*> control has the same program with an argument that the function takes.
IDENTIFICATION DIVISION.
PROGRAM-ID. INTEGERF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC X.
01 R PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE R = FUNCTION MOD (FUNCTION SECONDS-PAST-MIDNIGHT 2) *> <<
    MOVE R TO E
    DISPLAY "SECONDS-PAST-MIDNIGHT " E
    STOP RUN.
