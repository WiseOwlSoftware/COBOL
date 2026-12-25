*>--- conformance-case
*> id: scr-sr-using-a-report-sum-counter-control
*> rules: [2002-SR-13.16.59.2-3, 2014-SR-13.18.61.2-3, SR-13.18.61.3-3, 2002-SR-13.7.5.1.3-1, 2014-SR-13.8.5.1.3-1,
*>    SR-13.8.6.2.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-using-a-report-sum-counter: the same program with the USING clause naming WS-A, an item of
*> the working-storage section, in place of the sum counter RS-T.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC111.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "SRC111.rpt".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS RR.
WORKING-STORAGE SECTION.
01  WS-A PIC 9(3) VALUE 1.
REPORT SECTION.
RD  RR CONTROL IS FINAL PAGE LIMIT IS 60 LINES.
01  DET TYPE DETAIL LINE PLUS 1.
    05  COLUMN 1 PIC 9(3) SOURCE WS-A.
01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
    05  RS-T COLUMN 1 PIC 9(3) SUM WS-A.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC 9(3) USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
