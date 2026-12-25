*>--- conformance-case
*> id: numeric_data_items_of_smallest_algebraic
*> rules: [SR-8.4.3.2.3-8, AR-15.83.3-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of smallest-algebraic-of-a-numeric-edited-item and the
*> other tests that name it: each function has an argument of the number,
*> class, category and type that its definition asks for (§2023:8.4.3.2.3
*> SR8). The flagged tests replace the argument in one statement each.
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
    COMPUTE E = FUNCTION SMALLEST-ALGEBRAIC (N3)
    DISPLAY "INTEGER " E
    STOP RUN.
