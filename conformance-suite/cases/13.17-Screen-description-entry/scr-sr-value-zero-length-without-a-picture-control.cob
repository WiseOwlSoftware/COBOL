*>--- conformance-case
*> id: scr-sr-value-zero-length-without-a-picture-control
*> rules: [SR-13.17.3-10, 2014-SR-13.17.2-10]
*> accept: {from: 2014}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-value-zero-length-without-a-picture: the same program with a literal of one character in the
*> VALUE clause of the screen item that has no PICTURE clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC047.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE 2 COLUMN 1 VALUE "B".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
