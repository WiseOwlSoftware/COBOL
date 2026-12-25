*>--- conformance-case
*> id: scr-sr-full-with-justified-control
*> rules: [2002-SR-13.15.2-8, 2014-SR-13.17.2-8, SR-13.17.3-8]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-full-with-justified: the same program without the violation;
*> the item with the FULL clause has no JUSTIFIED clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC014.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-A FULL.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
