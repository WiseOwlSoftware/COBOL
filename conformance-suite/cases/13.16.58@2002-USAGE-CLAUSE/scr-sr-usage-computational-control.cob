*>--- conformance-case
*> id: scr-sr-usage-computational-control
*> rules: [2002-SR-13.16.58.2-16, 2014-SR-13.18.60.2-17, SR-13.18.60.3-17]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of scr-sr-usage-computational: the same program without the violation; the item has no USAGE clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC047.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9(3) VALUE 1.
01  WS-B PIC 1(3) VALUE B"101".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC 9(3) FROM WS-N.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
