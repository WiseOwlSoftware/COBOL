*>--- conformance-case
*> id: scr-sr-value-alphanumeric-literal-usage-national-control
*> rules: [2002-SR-13.16.61.2-13, 2014-SR-13.18.63.2-14, SR-13.18.63.3-15, 2002-SR-13.16.61.2-5,
*>    2014-SR-13.18.63.2-5, SR-13.18.63.3-5]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-value-alphanumeric-literal-usage-national: the same program with a national literal in the
*> VALUE clause of the screen item of usage national.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC039.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC N(3) USAGE NATIONAL VALUE N"ABC".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
