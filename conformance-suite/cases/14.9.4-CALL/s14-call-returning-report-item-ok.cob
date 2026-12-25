      *>--- conformance-case
      *> id: s14-call-returning-report-item-ok
      *> rules: [2002-SR-14.8.4.2-7, 2014-SR-14.9.4.2-7, SR-14.9.4.3-7]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of s14-call-returning-report-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RSUM-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "S14RSUM-C.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F REPORT R1.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 W PIC 9(4) VALUE 0.
       REPORT SECTION.
       RD R1 CONTROL FINAL PAGE LIMIT 10 HEADING 1 FIRST DETAIL 2.
       01 D1 TYPE DE LINE PLUS 1.
          05 COLUMN 1 PIC 999 SOURCE N.
       01 F1 TYPE CF FINAL LINE PLUS 1.
          05 S1 COLUMN 1 PIC 9(4) SUM N.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           INITIATE R1
           CALL "S14RSUMS-C" RETURNING W
           IF W = 42 DISPLAY "GOT 42" END-IF
           TERMINATE R1
           CLOSE F
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RSUMS-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
       P1.
           MOVE 42 TO R
           GOBACK.
       END PROGRAM S14RSUMS-C.
       END PROGRAM S14RSUM-C.
