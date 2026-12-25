*>--- conformance-case
*> id: scr-sr-value-numeric-literal-without-a-picture-control
*> rules: [2002-SR-13.15.2-7, 2014-SR-13.17.2-7, SR-13.17.3-7, 2002-SR-13.16.61.2-13, 2014-SR-13.18.63.2-14,
*>    SR-13.18.63.3-15, 2014-SR-13.17.2-10, SR-13.17.3-10]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-value-numeric-literal-without-a-picture: the same program without the violation;
*> the literal of the VALUE clause is the alphanumeric literal
*> "123" in place of the numeric literal 123.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC118.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "123".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
