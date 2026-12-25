*>--- conformance-case
*> id: arguments_of_one_class_of_max_and_min
*> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8, 2002-SR-8.4.2.2.2-6,
*>    AR-15.59.3-2, 2014-AR-15.55.2-2, 2002-AR-15.47.2-2, AR-15.63.3-2,
*>    2014-AR-15.59.2-2, 2002-AR-15.51.2-2, AR-15.71.3-3,
*>    2014-AR-15.66.2-3, 2002-AR-15.58.2-2, AR-15.72.3-3,
*>    2014-AR-15.67.2-3, 2002-AR-15.59.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of max-arguments-of-two-classes and the other tests that
*> name it: each function has an argument of the number, class, category
*> and type that its definition asks for (§2023:8.4.3.2.3 SR8). The
*> flagged tests replace the argument in one statement each.
IDENTIFICATION DIVISION.
PROGRAM-ID. ARGUMENT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE IS AB.
SPECIAL-NAMES.
    ALPHABET AB IS "A" "B".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XA PIC X VALUE "A".
01 XB PIC X VALUE "B".
01 N1 PIC 9 VALUE 1.
01 E PIC X.
01 R PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION MAX (XA XB) TO E
    DISPLAY "MAX     " E
    MOVE FUNCTION MIN (XA XB) TO E
    DISPLAY "MIN     " E
    MOVE FUNCTION ORD-MAX (XA XB) TO R MOVE R TO E
    DISPLAY "ORD-MAX " E
    MOVE FUNCTION ORD-MIN (XA XB) TO R MOVE R TO E
    DISPLAY "ORD-MIN " E
    STOP RUN.
