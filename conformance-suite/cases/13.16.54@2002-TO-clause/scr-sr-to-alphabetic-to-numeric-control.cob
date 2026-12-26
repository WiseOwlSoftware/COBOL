*>--- conformance-case
*> id: scr-sr-to-alphabetic-to-numeric-control
*> rules: [2002-SR-13.16.54.2-1, 2014-SR-13.18.56.2-1, SR-13.18.56.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of scr-sr-to-alphabetic-to-numeric: the same program without the violation; the screen item is
*> alphanumeric.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC031.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-X PIC X(3) VALUE SPACES.
01  WS-N PIC 9(3) VALUE 7.
01  WS-NAT PIC N(3) VALUE N"ABC".
01  WS-C PIC A(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-N.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
