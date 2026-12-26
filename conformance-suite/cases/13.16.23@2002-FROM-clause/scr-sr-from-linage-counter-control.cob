*>--- conformance-case
*> id: scr-sr-from-linage-counter-control
*> rules: [2002-SR-13.16.23.2-1, 2014-SR-13.18.25.2-1, SR-13.18.25.3-1,
*>    2002-SR-8.4.2.13.2-1, 2014-SR-8.4.2.14.2-1, SR-8.4.3.14.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2, A.4.11]
*> source-format: free
*>---
*> The control of scr-sr-from-linage-counter: the same program without the violation; the FROM clause names WS-A, an
*> item of the working-storage section, in place of LINAGE-COUNTER.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRLC1C.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "SRLC1C.txt".
DATA DIVISION.
FILE SECTION.
FD  PRT LINAGE IS 10 LINES.
01  PRT-REC PIC X(20).
WORKING-STORAGE SECTION.
01  WS-A PIC 9(3) VALUE 1.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC 9(3) FROM WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
