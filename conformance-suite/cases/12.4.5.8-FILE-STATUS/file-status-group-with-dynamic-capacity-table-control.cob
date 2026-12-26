*>--- conformance-case
*> id: file-status-group-with-dynamic-capacity-table-control
*> rules: [SR-12.4.5.8.3-3, 2014-SR-12.4.4.7.2-3]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of file-status-group-with-dynamic-capacity-table: the table of G
*> has two occurrences.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BFSDC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "r3bfsd.dat"
        FILE STATUS IS G.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X.
WORKING-STORAGE SECTION.
01 G.
    05 T PIC X OCCURS 2.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
