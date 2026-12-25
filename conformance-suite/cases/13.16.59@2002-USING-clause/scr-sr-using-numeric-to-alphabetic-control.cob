*>--- conformance-case
*> id: scr-sr-using-numeric-to-alphabetic-control
*> rules: [2002-SR-13.16.59.2-1, 2014-SR-13.18.61.2-1, SR-13.18.61.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of scr-sr-using-numeric-to-alphabetic: the same program without the violation; the clause names an
*> alphanumeric item.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC037.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-X PIC X(3) VALUE SPACES.
01  WS-N PIC 9(3) VALUE 7.
01  WS-NAT PIC N(3) VALUE N"ABC".
01  WS-C PIC A(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC 9(3) USING WS-X.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
