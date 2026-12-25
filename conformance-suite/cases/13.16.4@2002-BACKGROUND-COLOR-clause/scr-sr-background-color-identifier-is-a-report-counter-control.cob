*>--- conformance-case
*> id: scr-sr-background-color-identifier-is-a-report-counter-control
*> rules: [2002-SR-13.16.4.2-1, 2014-SR-13.18.4.2-1, SR-13.18.4.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-background-color-identifier-is-a-report-counter: the same program with the BACKGROUND-COLOR
*> clause naming WS-A, an unsigned integer item of the working-storage section, in place of PAGE-COUNTER.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC117.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "SRC117.rpt".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS RR.
WORKING-STORAGE SECTION.
01  WS-A PIC 9(3) VALUE 1.
REPORT SECTION.
RD  RR PAGE LIMIT IS 60 LINES.
01  DET TYPE DETAIL LINE PLUS 1.
    05  COLUMN 1 PIC 9(3) SOURCE WS-A.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A" BACKGROUND-COLOR IS WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
