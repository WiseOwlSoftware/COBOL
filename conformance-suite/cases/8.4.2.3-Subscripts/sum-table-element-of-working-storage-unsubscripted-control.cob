*>--- conformance-case
*> id: sum-table-element-of-working-storage-unsubscripted-control
*> rules: [SR-8.4.2.3.3-5, 2014-SR-8.4.1.2.2-5]
*> accept: {from: 2014}
*> requires: [A.4.11]
*> source-format: free
*>---
*> The control of sum-table-element-of-working-storage-unsubscripted: the table element in the SUM clause is subscripted.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUMNOSUC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPT ASSIGN TO "SUMNOSUC.TXT".
DATA DIVISION.
FILE SECTION.
FD  RPT REPORT IS R1.
WORKING-STORAGE SECTION.
01  WS-T.
    05  WS-N PIC 9 OCCURS 3 TIMES VALUE 1.
REPORT SECTION.
RD  R1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
01  TYPE DE LINE PLUS 1.
    03  COLUMN 1 PIC X(2) VALUE "D=".
01  TYPE CF FINAL LINE PLUS 1.
    03  COLUMN 1 PIC 9(5) SUM WS-N (2).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "ACCEPTED"
    STOP RUN.
