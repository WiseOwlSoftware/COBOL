*>--- conformance-case
*> id: sum-in-a-control-heading-of-a-detail-item-flagged
*> rules: [2002-SR-13.16.52.2-3, 2014-SR-13.18.54.2-4, SR-13.18.54.3-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1294-sum-data-name-group-types-ok
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:13.18.54.3 SR4 f) (§2014:13.18.54.2 SR4 f, §2002:13.16.52.2 SR3 f): where data-name-1 is an entry of another
*> report group, "only the following combinations of report types of each report group are permitted", and the current
*> report group of the four that follow is a control footing, a detail, a report footing or a page footing. DA is an
*> entry of a detail, and the entry that sums it is in a control heading. In the control that entry sums WS-A. Fails if a
*> current report group of a type that the list does not name is not looked at.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUMINCH.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "SUMINCH.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  WS-A PIC 99 VALUE 0.
01  WS-B PIC 99 VALUE 0.
01  WS-C PIC 99 VALUE 0.
REPORT SECTION.
RD  R CONTROL IS FINAL PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3.
01  TYPE PH LINE 1.
    05  COLUMN 1 PIC 999 SUM WS-A.
01  TYPE CH FINAL LINE PLUS 1.
    05  COLUMN 1 PIC 999 SUM DA. *> <<
01  DET TYPE DE LINE PLUS 1.
    05  DA COLUMN 1 PIC 99 SOURCE WS-A.
    05  DT COLUMN 5 PIC 999 SUM WS-A.
01  CFF TYPE CF FINAL LINE PLUS 1.
    05  T1 COLUMN 1 PIC 999 SUM DA.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
