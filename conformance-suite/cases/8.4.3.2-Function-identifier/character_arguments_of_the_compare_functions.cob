*>--- conformance-case
*> id: character_arguments_of_the_compare_functions
*> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8, 2002-SR-8.4.2.2.2-6,
*>    AR-15.51.3-1, 2014-AR-15.47.2-1, 2002-AR-15.40.2-1, AR-15.51.3-2,
*>    2014-AR-15.47.2-2, 2002-AR-15.40.2-2, AR-15.85.3-1,
*>    2014-AR-15.79.2-1, 2002-AR-15.69.2-1, AR-15.85.3-2,
*>    2014-AR-15.79.2-2, 2002-AR-15.69.2-2, AR-15.85.3-6, AR-15.85.3-5,
*>    2002-AR-15.69.2-4, 2014-AR-15.79.2-5]
*> accept: {from: 2002}
*> requires: [A.3-25, A.4.9]
*> source-format: free
*>---
*> The control of locale-compare-numeric-argument-1 and the other tests
*> that name it: each function has an argument of the number, class,
*> category and type that its definition asks for (§2023:8.4.3.2.3 SR8).
*> The flagged tests replace the argument in one statement each.
IDENTIFICATION DIVISION.
PROGRAM-ID. CHARACTE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AB IS "a" "b"
    ORDER TABLE OT IS SUITE-ORDER-TABLE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X3 PIC X(3) VALUE "ab".
01 N3 PIC 9(3) VALUE 123.
01 E PIC X.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION LOCALE-COMPARE (X3 "ab") TO E
    DISPLAY "LOCALE-COMPARE 1   " E
    MOVE FUNCTION LOCALE-COMPARE ("ab" X3) TO E
    DISPLAY "LOCALE-COMPARE 2   " E
    MOVE FUNCTION STANDARD-COMPARE (X3 "ab") TO E
    DISPLAY "STANDARD-COMPARE 1 " E
    MOVE FUNCTION STANDARD-COMPARE ("ab" X3) TO E
    DISPLAY "STANDARD-COMPARE 2 " E
    MOVE FUNCTION STANDARD-COMPARE ("ab" X3 1) TO E
    DISPLAY "LEVEL              " E
    MOVE FUNCTION STANDARD-COMPARE ("ab" X3 OT 1) TO E
    DISPLAY "TABLE              " E
    STOP RUN.
