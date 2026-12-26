*>--- conformance-case
*> id: scr-sr-occurs-group-line-without-plus-control
*> rules: [2002-SR-13.16.36.2-14, 2014-SR-13.18.38.2-15, SR-13.18.38.3-15]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of scr-sr-occurs-group-line-without-plus: the same program without the violation; the LINE clause of
*> the group has the PLUS phrase.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRXOCGRK.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE PLUS 1 OCCURS 3 TIMES.
        10  COLUMN PLUS 1 VALUE "*".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
