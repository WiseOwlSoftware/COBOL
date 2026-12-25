*>--- conformance-case
*> id: 2002-SR-13_16_33_2-12-2-control
*> rules: [2002-SR-13.16.33.2-12, 2014-SR-13.18.35.2-12, SR-13.18.35.3-12]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of 2002-SR-13_16_33_2-12-2: the same program without the violation; the item WS-N is an unsigned
*> integer.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC018.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 99 VALUE 1.
SCREEN SECTION.
01  SCR.
    05  LINE WS-N COLUMN 1 VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
