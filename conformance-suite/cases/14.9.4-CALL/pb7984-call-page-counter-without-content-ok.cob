      *>--- conformance-case
      *> id: pb7984-call-page-counter-without-content-ok
      *> rules: [SR-14.9.4.3-20, 2002-SR-14.8.4.2-17,
      *>    2014-SR-14.9.4.2-20]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of pb7984-call-page-counter-without-content:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7984B-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB7984B-C.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F REPORT R1.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 7.
       REPORT SECTION.
       RD R1 CONTROL FINAL PAGE LIMIT 10 HEADING 1 FIRST DETAIL 2.
       01 D1 TYPE DE LINE PLUS 1.
          05 COLUMN 1 PIC 999 SOURCE N.
       01 F1 TYPE CF FINAL LINE PLUS 1.
          05 S1 COLUMN 1 PIC 9(4) SUM N.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           INITIATE R1.
           GENERATE D1.
           GENERATE D1.
           CALL "PB7984BS-C" AS NESTED USING BY CONTENT
               PAGE-COUNTER.
           TERMINATE R1.
           CLOSE F.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7984BS-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(6).
       PROCEDURE DIVISION USING L.
           IF L = 1 DISPLAY "PAGE 1" END-IF.
           MOVE 9 TO L.
           GOBACK.
       END PROGRAM PB7984BS-C.
       END PROGRAM PB7984B-C.
