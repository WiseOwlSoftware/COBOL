*>--- conformance-case
*> id: scr-sr-to-a-group-with-dynamic-capacity-table-control
*> rules: [SR-13.18.56.3-2, 2014-SR-13.18.56.2-2]
*> accept: {from: 2014}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of scr-sr-to-a-group-with-dynamic-capacity-table: the same program
*> with a table of fixed capacity.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7D2STC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-G.
   05 WS-F PIC X(2).
   05 WS-T PIC X OCCURS 3.
SCREEN SECTION.
01 SCR.
   05 LINE 1 COLUMN 1 PIC X(5) TO WS-G.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
