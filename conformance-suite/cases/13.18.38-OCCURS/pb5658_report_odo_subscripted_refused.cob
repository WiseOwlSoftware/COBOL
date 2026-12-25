      *>--- conformance-case
      *> id: pb5658_report_odo_subscripted_refused
      *> rules: [SR-13.18.38.3-2, 2014-SR-13.18.38.2-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: pb5658_report_odo_subscripted_refused-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR2, for a report group entry (format 3):
      *> "Data-name-1 and data-name-2 shall not be subscripted." The
      *> counter is written CNT (2). COBOL 2002 has no such rule
      *> (pb5658_report_odo_subscripted).
      *> Fails if the compiler asks this of a data description entry
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658R2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "p5658r2.prt".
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
<<             03  COLUMN 1 PIC X OCCURS 1 TO 3 DEPENDING ON CNT (2)
                       STEP 2 VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
