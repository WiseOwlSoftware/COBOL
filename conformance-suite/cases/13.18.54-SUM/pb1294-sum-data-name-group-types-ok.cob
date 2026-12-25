*>--- conformance-case
*> id: pb1294-sum-data-name-group-types-ok
*> rules: [SR-13.18.54.3-4, 2014-SR-13.18.54.2-4, 2002-SR-13.16.52.2-3]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> Control of pb1294-sum-data-name-group-types and of the flagged tests sum-in-a-control-heading-of-a-detail-item-flagged
*> and sum-in-a-page-heading-of-a-detail-item-flagged: DT of the detail and the entries of the two headings sum the item
*> WS-A of the working-storage section.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1294NC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB1294NC.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  WS-A PIC 99 VALUE 0.
REPORT SECTION.
RD  R CONTROL IS FINAL PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3.
01  TYPE PH LINE 1.
    05  COLUMN 1 PIC 999 SUM WS-A.
01  TYPE CH FINAL LINE PLUS 1.
    05  COLUMN 1 PIC 999 SUM WS-A.
01  DET TYPE DE LINE PLUS 1.
    05  DA COLUMN 1 PIC 99 SOURCE WS-A.
    05  DT COLUMN 5 PIC 999 SUM WS-A.
01  CFF TYPE CF FINAL LINE PLUS 1.
    05  T1 COLUMN 1 PIC 999 SUM DA.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
