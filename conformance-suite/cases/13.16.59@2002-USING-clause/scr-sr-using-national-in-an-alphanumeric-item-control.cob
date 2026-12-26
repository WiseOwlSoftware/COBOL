*>--- conformance-case
*> id: scr-sr-using-national-in-an-alphanumeric-item-control
*> rules: [2002-SR-13.16.59.2-2, 2014-SR-13.18.61.2-2, SR-13.18.61.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of scr-sr-using-national-in-an-alphanumeric-item: the same program without the violation; the screen
*> item is national too.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRXUSNAK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-C PIC N(3).
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC N(3) USING WS-C.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
