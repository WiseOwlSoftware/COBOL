*>--- conformance-case
*> id: smallest-algebraic-of-an-integer-function
*> rules: [SR-8.4.3.2.3-8, AR-15.83.3-1]
*> flag: {kind: syntax, at: {from: 2023},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: numeric_data_items_of_smallest_algebraic
*> source-format: free
*>---
*> Argument-1 of SMALLEST-ALGEBRAIC is a data item of category numeric;
*> INTEGER is a function (§2023:15.83.3 AR1, §2023:8.4.3.2.3 SR8). The
*> control has the same program with an argument that the function takes.
IDENTIFICATION DIVISION.
PROGRAM-ID. NUMERICD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N3 PIC 9V99 VALUE 1.
01 D3 PIC 9.99.
01 E PIC 9.99.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION SMALLEST-ALGEBRAIC (N3)
    DISPLAY "EDITED  " E
    COMPUTE E = FUNCTION SMALLEST-ALGEBRAIC (N3)
    DISPLAY "LITERAL " E
    COMPUTE E = FUNCTION SMALLEST-ALGEBRAIC (N3)
    DISPLAY "NUMERIC " E
    COMPUTE E = FUNCTION SMALLEST-ALGEBRAIC (FUNCTION INTEGER (N3)) *> <<
    DISPLAY "INTEGER " E
    STOP RUN.
