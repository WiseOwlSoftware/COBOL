*>--- conformance-case
*> id: scr-sr-value-numeric-literal-usage-national-control
*> rules: [2002-SR-13.16.61.2-13, 2014-SR-13.18.63.2-14, SR-13.18.63.3-15]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of scr-sr-value-numeric-literal-usage-national: the same program without the violation; the entry has
*> no USAGE clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC054.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC 9(2) VALUE 12.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
