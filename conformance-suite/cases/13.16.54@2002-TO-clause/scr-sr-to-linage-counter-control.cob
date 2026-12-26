*>--- conformance-case
*> id: scr-sr-to-linage-counter-control
*> rules: [2002-SR-13.16.54.2-2, 2014-SR-13.18.56.2-2, SR-13.18.56.3-2,
*>    2002-SR-8.4.2.13.2-1, 2014-SR-8.4.2.14.2-1, SR-8.4.3.14.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2, A.4.11]
*> source-format: free
*>---
*> The control of scr-sr-to-linage-counter: the same program without the violation; the TO clause names WS-A, an item
*> of the working-storage section, in place of LINAGE-COUNTER.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRLC2C.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "SRLC2C.txt".
DATA DIVISION.
FILE SECTION.
FD  PRT LINAGE IS 10 LINES.
01  PRT-REC PIC X(20).
WORKING-STORAGE SECTION.
01  WS-A PIC 9(3) VALUE 1.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC 9(3) TO WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
