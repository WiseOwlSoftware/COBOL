*>--- conformance-case
*> id: scr-sr-occurs-with-a-step-phrase-control
*> rules: [2002-SR-13.16.36.2-10, 2014-SR-13.18.38.2-11, SR-13.18.38.3-11]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of scr-sr-occurs-with-a-step-phrase: the same program without the violation; the OCCURS clause has no
*> optional phrase.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC041.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE PLUS 1 COLUMN 1 VALUE "ABC" OCCURS 3 TIMES.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
