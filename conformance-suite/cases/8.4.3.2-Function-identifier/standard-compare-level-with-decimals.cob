*>--- conformance-case
*> id: standard-compare-level-with-decimals
*> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8, 2002-SR-8.4.2.2.2-6, AR-15.85.3-6, 2014-AR-15.79.2-6, 2002-AR-15.69.2-5]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: character_arguments_of_the_compare_functions
*> requires: [A.3-25, A.4.9]
*> source-format: free
*>---
*> Argument-4 of STANDARD-COMPARE is an integer; 1.5 is none
*> (§2023:15.85.3 AR6, §2023:8.4.3.2.3 SR8). The control has the same
*> program with an argument that the function takes.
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
    MOVE FUNCTION STANDARD-COMPARE ("ab" X3 1.5) TO E *> <<
    DISPLAY "LEVEL              " E
    MOVE FUNCTION STANDARD-COMPARE ("ab" X3 OT 1) TO E
    DISPLAY "TABLE              " E
    STOP RUN.
