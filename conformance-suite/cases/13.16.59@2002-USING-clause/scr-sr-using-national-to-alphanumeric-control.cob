*>--- conformance-case
*> id: scr-sr-using-national-to-alphanumeric-control
*> rules: [2002-SR-13.16.59.2-1, 2014-SR-13.18.61.2-1, SR-13.18.61.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of scr-sr-using-national-to-alphanumeric: the same program without the violation; the clause names a
*> national item.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC036.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-X PIC X(3) VALUE SPACES.
01  WS-N PIC 9(3) VALUE 7.
01  WS-NAT PIC N(3) VALUE N"ABC".
01  WS-C PIC A(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC N(3) USING WS-NAT.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
