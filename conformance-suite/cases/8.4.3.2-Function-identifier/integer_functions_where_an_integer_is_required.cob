*>--- conformance-case
*> id: integer_functions_where_an_integer_is_required
*> rules: [SR-8.4.3.2.3-11, 2014-SR-8.4.2.2.2-11, RV-15.80.1-p2,
*>    2014-RV-15.75-p2]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of seconds-past-midnight-as-an-integer and the other tests
*> that name it: each function has an argument of the number, class,
*> category and type that its definition asks for (§2023:8.4.3.2.3 SR11).
*> The flagged tests replace the argument in one statement each.
IDENTIFICATION DIVISION.
PROGRAM-ID. INTEGERF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC X.
01 R PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE R = FUNCTION MOD (FUNCTION LENGTH ("AB") 2)
    MOVE R TO E
    DISPLAY "SECONDS-PAST-MIDNIGHT " E
    STOP RUN.
