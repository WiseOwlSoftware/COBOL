*>--- conformance-case
*> id: scr-sr-occurs-with-an-indexed-phrase-control
*> rules: [2002-SR-13.16.36.2-10, 2014-SR-13.18.38.2-11, SR-13.18.38.3-11]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-occurs-with-an-indexed-phrase: the same program with the OCCURS clause of the screen item
*> without the INDEXED phrase.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC026.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE PLUS 1 COLUMN 1 VALUE "ABC" OCCURS 3 TIMES.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
