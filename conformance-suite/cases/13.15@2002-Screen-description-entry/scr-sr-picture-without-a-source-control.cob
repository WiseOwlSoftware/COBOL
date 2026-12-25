*>--- conformance-case
*> id: scr-sr-picture-without-a-source-control
*> rules: [2002-SR-13.15.2-7, 2014-SR-13.17.2-7, SR-13.17.3-7]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-picture-without-a-source: the same program without the violation;
*> the item with the PICTURE clause has a FROM clause with a
*> literal.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC010.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE 2 COLUMN 1 PIC X(3) FROM "ABC".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
