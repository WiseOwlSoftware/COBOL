*>--- conformance-case
*> id: scr-sr-using-line-counter-control
*> rules: [2002-SR-13.16.59.2-3, 2014-SR-13.18.61.2-3, SR-13.18.61.3-3,
*>    2002-SR-8.4.2.14.2-3, 2014-SR-8.4.2.15.2-3, SR-8.4.3.15.3-3]
*> accept: {from: 2002}
*> requires: [A.4.2, A.4.11]
*> source-format: free
*>---
*> The control of scr-sr-using-line-counter: the same program without the violation; the USING clause names WS-A, an
*> item of the working-storage section, in place of LINE-COUNTER.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRLC5C.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "SRLC5C.rpt".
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
    05  LINE 1 COLUMN 1 PIC 9(3) USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
