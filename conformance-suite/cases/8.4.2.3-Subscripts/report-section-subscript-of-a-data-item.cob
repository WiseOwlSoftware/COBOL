*>--- conformance-case
*> id: report-section-subscript-of-a-data-item
*> rules: [SR-8.4.2.3.3-8, 2014-SR-8.4.1.2.2-8, 2002-SR-8.4.1.2.2-8]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> The control of the three tests pb1474-source-subscripted-by-line-counter,
*> pb1474-source-expression-subscripted-by-page-counter and pb1474-sum-addend-subscripted-by-sum-counter: in each clause the
*> subscript is WK, an item of the working-storage section.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23R8RC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPT ASSIGN TO "S23R8RC".
DATA DIVISION.
FILE SECTION.
FD RPT REPORT IS R1.
WORKING-STORAGE SECTION.
01 WK PIC 9 VALUE 1.
01 TB.
   05 TE PIC 9 OCCURS 9 VALUE 1.
REPORT SECTION.
RD R1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
01 D1 TYPE IS DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC 99 SOURCE IS TE(WK).
   05 COLUMN 5 PIC 99 SOURCE IS TE(WK) + 1.
01 TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
   05 DSUM COLUMN 1 PIC 99 SUM WK.
   05 COLUMN 5 PIC 99 SUM TE(WK).
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT RPT.
    INITIATE R1.
    GENERATE D1.
    TERMINATE R1.
    CLOSE RPT.
    DISPLAY "DONE".
    STOP RUN.
