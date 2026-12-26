*>--- conformance-case
*> id: scr-sr-using-noninteger-in-an-alphanumeric-item-control
*> rules: [2002-SR-13.16.59.2-2, 2014-SR-13.18.61.2-2, SR-13.18.61.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of scr-sr-using-noninteger-in-an-alphanumeric-item: the same program without the violation; the screen
*> item is numeric-edited.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRXUSNIK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-C PIC 9V9.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC 9.9 USING WS-C.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
