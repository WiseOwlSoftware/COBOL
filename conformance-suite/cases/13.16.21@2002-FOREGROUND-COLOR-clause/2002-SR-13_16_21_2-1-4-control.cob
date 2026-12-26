*>--- conformance-case
*> id: 2002-SR-13_16_21_2-1-4-control
*> rules: [2002-SR-13.16.21.2-1, 2014-SR-13.18.23.2-1, SR-13.18.23.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of 2002-SR-13_16_21_2-1-4: the same program without the violation; the item WS-N is an unsigned
*> integer.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC023.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 99 VALUE 1.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 FOREGROUND-COLOR WS-N VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
