*>--- conformance-case
*> id: constant-length-of-a-group-with-a-dynamic-table-control
*> rules: [2014-SR-13.10.2-12, SR-13.10.3-12]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of constant-length-of-a-group-with-a-dynamic-table: T is a table of three occurrences, so G is a
*> group of fixed length, 2 + 3 characters.
IDENTIFICATION DIVISION.
PROGRAM-ID. CLGDT-C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 A PIC X(2).
   05 T PIC X OCCURS 3.
01 K CONSTANT AS LENGTH OF G.
01 N PIC 9(2) VALUE 0.
PROCEDURE DIVISION.
M-P.
    MOVE K TO N
    IF N = 5 DISPLAY "K IS 5" ELSE DISPLAY "K IS NOT 5" END-IF
    STOP RUN.
