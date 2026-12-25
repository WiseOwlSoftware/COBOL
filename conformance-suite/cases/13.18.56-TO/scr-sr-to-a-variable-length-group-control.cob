*>--- conformance-case
*> id: scr-sr-to-a-variable-length-group-control
*> rules: [SR-13.18.56.3-2, 2014-SR-13.18.56.2-2]
*> accept: {from: 2014}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-to-a-variable-length-group: the same program with WS-D described without the DYNAMIC LENGTH
*> clause, so that the group WS-G of the TO clause has a fixed length.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC045.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-G.
    05  WS-F PIC X(2).
    05  WS-D PIC X.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(5) TO WS-G.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
