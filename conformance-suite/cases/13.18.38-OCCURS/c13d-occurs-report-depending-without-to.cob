      *>--- conformance-case
      *> id: c13d-occurs-report-depending-without-to
      *> rules: [SR-13.18.38.3-24, 2014-SR-13.18.38.2-24,
      *>     2002-SR-13.16.36.2-21]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-occurs-report-depending-without-to-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR24: the TO and DEPENDING phrases shall be
      *> both absent or both present. DEPENDING is written alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D432.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d432.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
<<             03  COLUMN 1 PIC X OCCURS 3 DEPENDING N STEP 2 VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
