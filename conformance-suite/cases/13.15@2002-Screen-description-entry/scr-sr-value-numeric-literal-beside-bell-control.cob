*>--- conformance-case
*> id: scr-sr-value-numeric-literal-beside-bell-control
*> rules: [2002-GR-13.15.3-3, 2014-SR-13.17.2-10, SR-13.17.3-10]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of scr-sr-value-numeric-literal-beside-bell: the same program without the violation; the entry has the
*> PICTURE clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC055.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 BELL PIC 9(3) VALUE 123.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
