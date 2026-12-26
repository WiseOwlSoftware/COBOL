*>--- conformance-case
*> id: scr-sr-sign-with-a-locale-picture-control
*> rules: [2002-SR-13.15.2-9, 2014-SR-13.17.2-9, SR-13.17.3-9]
*> accept: {from: 2002}
*> requires: [A.4.2, A.4.9]
*> source-format: free
*>---
*> The control of scr-sr-sign-with-a-locale-picture: the same program without the violation; the entry has no SIGN
*> clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRXLOCSK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC S9(4)V99 VALUE 12.5.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC +ZZZ9.99 LOCALE SIZE IS 14 FROM WS-N.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
