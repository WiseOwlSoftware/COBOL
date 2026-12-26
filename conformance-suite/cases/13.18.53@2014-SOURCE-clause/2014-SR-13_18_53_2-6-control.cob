      *>--- conformance-case
      *> id: 2014-SR-13_18_53_2-6-control
      *> rules: [2014-SR-13.18.53.2-6, SR-13.18.53.3-6,
      *>    2002-SR-13.16.51.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_53_2-6: the entry has 2
      *> repetitions and 2 operands.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D53SKC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "d53skc.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  A PIC X(3) VALUE "AAA".
       01  B PIC X(3) VALUE "BBB".
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DE.
           02  LINE PLUS 1 OCCURS 2 TIMES.
               03  GP OCCURS 3 TIMES STEP 8.
                   04 COLUMN 1 PIC XXX OCCURS 2 STEP 4 SOURCES A B.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE RPT
           DISPLAY "OK"
           STOP RUN.
