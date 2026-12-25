*>--- conformance-case
*> id: scr-sr-using-without-a-picture-control
*> rules: [2002-SR-13.15.2-7, 2014-SR-13.17.2-7, SR-13.17.3-7]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-using-without-a-picture: the same program without the violation;
*> the item with the USING clause has a PICTURE clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC013.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE 2 COLUMN 1 PIC X(3) USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
