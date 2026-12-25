*>--- conformance-case
*> id: seconds-past-midnight-as-an-integer
*> rules: [SR-8.4.3.2.3-11, 2014-SR-8.4.2.2.2-11]
*> flag: {kind: syntax, at: {from: 2014},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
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
