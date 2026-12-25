*>--- conformance-case
*> id: generate_report_name_prints_no_detail
*> rules: [2002-GR-14.8.15.3-5, 2014-GR-14.9.15.3-5, GR-14.9.16.4-5]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:14.9.16.4 GR5 (§2014:14.9.15.3 GR5, §2002:14.8.15.3 GR5): on the second and later GENERATE statements
*> "a) If a CONTROL clause is defined for the report, and a control break has been detected, each control footing
*> and control heading is printed", and "b) The specified detail is printed, unless summary reporting is
*> specified."
*> Each group takes one line, so LINE-COUNTER counts the groups printed. Two GENERATE statements name the detail:
*> 1, 2. GENERATE with the report-name is summary reporting: without a control break nothing is printed, 2; after
*> the change of K the control footing is, and no detail, 3.
*> A compiler that prints the detail for the report-name displays 3 and 5.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRNPND.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "grnpnd.txt".
DATA DIVISION.
FILE SECTION.
FD F REPORT IS R.
WORKING-STORAGE SECTION.
01 K PIC 9 VALUE 1.
01 E PIC Z9.
REPORT SECTION.
RD R CONTROL IS K PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 1 LAST DETAIL 18 FOOTING 20.
01 D1 TYPE DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC 9 SOURCE IS K.
01 C1 TYPE CONTROL FOOTING K LINE PLUS 1.
   05 COLUMN 1 PIC XX VALUE "CF".
PROCEDURE DIVISION.
M-P.
    OPEN OUTPUT F
    INITIATE R
    GENERATE D1
    MOVE LINE-COUNTER TO E
    DISPLAY "GENERATE D1            " E
    GENERATE D1
    MOVE LINE-COUNTER TO E
    DISPLAY "GENERATE D1            " E
    GENERATE R
    MOVE LINE-COUNTER TO E
    DISPLAY "GENERATE R             " E
    MOVE 2 TO K
    GENERATE R
    MOVE LINE-COUNTER TO E
    DISPLAY "GENERATE R, K CHANGED  " E
    TERMINATE R
    CLOSE F
    STOP RUN.
