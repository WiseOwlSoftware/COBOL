      *>--- conformance-case
      *> id: pb6350_group_compared_in_present_when
      *> rules: [GR-13.18.41.4-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.41.4 GR2: the condition of a PRESENT WHEN clause
      *> decides whether the report item is present. Each group holds
      *> the characters A1B2, which the function returns, so each
      *> condition is true and its line is printed: LINE-COUNTER is 2
      *> after a detail of two lines.
      *> The item of each group is numeric: a group moved for the
      *> comparison without its characters makes the condition false,
      *> and LINE-COUNTER is less.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB6350RF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "A1B2" TO R
           GOBACK.
       END FUNCTION PB6350RF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6350R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB6350RF.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRINT-FILE ASSIGN TO "PB6350R.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD PRINT-FILE REPORT IS PRINT-REPORT.
       WORKING-STORAGE SECTION.
       01 ONE PIC 9 VALUE 1.
       01 G5 VALUE "A1B2".
          05 L5 PIC 9(4).
       01 G6 VALUE "A1B2".
          05 L6 PIC 9(4).
       REPORT SECTION.
       RD PRINT-REPORT.
       01 D1 TYPE DETAIL.
          05 LINE PLUS 1 PRESENT WHEN G5 = FUNCTION PB6350RF.
             10 COLUMN 1 PIC X(3) VALUE "YES".
          05 LINE PLUS 1
             PRESENT WHEN ONE = 2 OR G6 = FUNCTION PB6350RF.
             10 COLUMN 1 PIC X(3) VALUE "YES".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRINT-FILE
           INITIATE PRINT-REPORT
           GENERATE D1
           IF LINE-COUNTER = 2 DISPLAY "BOTH LINES"
             ELSE DISPLAY "A LINE IS ABSENT" END-IF
           TERMINATE PRINT-REPORT
           CLOSE PRINT-FILE
           STOP RUN.
       END PROGRAM PB6350R.
