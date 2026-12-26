*>--- conformance-case
*> id: 2002-SR-13_16_36_2-14-2-control
*> rules: [2002-SR-13.16.36.2-14, 2014-SR-13.18.38.2-15, SR-13.18.38.3-15]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of 2002-SR-13_16_36_2-14-2: the same program without the violation; the LINE clause of the entry has
*> the PLUS phrase.
IDENTIFICATION DIVISION.
PROGRAM-ID. SROCCLIK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE PLUS 1 OCCURS 3 TIMES VALUE "*".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
