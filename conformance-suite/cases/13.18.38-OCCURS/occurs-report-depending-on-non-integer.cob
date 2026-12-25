      *>--- conformance-case
      *> id: occurs-report-depending-on-non-integer
      *> rules: [SR-13.18.38.3-17, 2014-SR-13.18.38.2-17,
      *>    2002-SR-13.16.36.2-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: occurs-report-integer-1-of-zero
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR17, for a report group entry (format 3):
      *> "Data-name-1 shall describe an integer." X has a digit after
      *> the decimal point.
      *> Fails if the compiler asks this of a data description entry
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCRNIF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ocrnif.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  X PIC 9V9 VALUE 2.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
<<             03  COLUMN 1 PIC X OCCURS 0 TO 3 DEPENDING ON X
                       STEP 2 VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
