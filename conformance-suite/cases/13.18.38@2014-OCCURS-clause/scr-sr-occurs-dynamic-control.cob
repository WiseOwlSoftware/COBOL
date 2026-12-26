*>--- conformance-case
*> id: scr-sr-occurs-dynamic-control
*> rules: [2014-SR-13.18.38.2-11, SR-13.18.38.3-11]
*> accept: {from: 2014}
*> requires: [A.4.2, A.4.4]
*> source-format: free
*>---
*> The control of scr-sr-occurs-dynamic: the same program without the violation; the OCCURS clause is of format 1.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC042.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE PLUS 1 COLUMN 1 ERASE EOL OCCURS 3 TIMES.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
