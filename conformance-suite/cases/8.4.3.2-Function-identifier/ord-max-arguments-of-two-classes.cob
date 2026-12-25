*>--- conformance-case
*> id: ord-max-arguments-of-two-classes
*> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8, 2002-SR-8.4.2.2.2-6,
*>    AR-15.71.3-3, 2014-AR-15.66.2-3, 2002-AR-15.58.2-2]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: arguments_of_one_class_of_max_and_min
*> source-format: free
*>---
*> The arguments of ORD-MAX are of one class; XA is alphanumeric and N1
*> numeric (§2023:15.71.3 AR3, §2023:8.4.3.2.3 SR8). The control has the
*> same program with an argument that the function takes.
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
    MOVE FUNCTION ORD-MAX (XA N1) TO R MOVE R TO E *> <<
    DISPLAY "ORD-MAX " E
    MOVE FUNCTION ORD-MIN (XA XB) TO R MOVE R TO E
    DISPLAY "ORD-MIN " E
    STOP RUN.
