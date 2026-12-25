      *>--- conformance-case
      *> id: pb5658_report_odo_subscripted_refused-ok
      *> rules: [SR-13.18.38.3-2, 2014-SR-13.18.38.2-2]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of pb5658_report_odo_subscripted_refused: the
      *> counter CNT-B is no table element and is written without a
      *> subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658R2K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "p5658r2k.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  CNT-T.
           05  CNT PIC 9 OCCURS 2.
           05  CNT-B PIC 9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X OCCURS 1 TO 3 DEPENDING ON CNT-B
                       STEP 2 VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
