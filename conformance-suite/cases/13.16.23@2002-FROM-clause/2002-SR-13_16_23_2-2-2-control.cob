*>--- conformance-case
*> id: 2002-SR-13_16_23_2-2-2-control
*> rules: [2002-SR-13.16.23.2-2, 2014-SR-13.18.25.2-2, SR-13.18.25.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of 2002-SR-13_16_23_2-2-2: the same program without the violation; the item WS-C is alphanumeric.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC029.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-C PIC X(3) VALUE "123".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC 9(3) FROM WS-C.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
