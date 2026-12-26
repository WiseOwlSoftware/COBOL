*>--- conformance-case
*> id: screen-from-table-element-without-occurs-control
*> rules: [SR-8.4.2.3.3-5, 2014-SR-8.4.1.2.2-5]
*> accept: {from: 2014}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of screen-from-table-element-without-occurs: the table element in the FROM clause is subscripted.
IDENTIFICATION DIVISION.
PROGRAM-ID. SCRNOOCC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-T.
    05  WS-E PIC X(3) OCCURS 3 TIMES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) FROM WS-E (2).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
