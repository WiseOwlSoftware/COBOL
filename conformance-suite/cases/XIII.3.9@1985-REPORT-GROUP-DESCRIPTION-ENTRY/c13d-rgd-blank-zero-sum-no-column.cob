      *>--- conformance-case
      *> id: c13d-rgd-blank-zero-sum-no-column
      *> rules: [1985-SR-XIII.3.9.3-11]
      *> flag: {kind: syntax, at: [85]}
      *> control: c13d-rgd-blank-zero-sum-no-column-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.9.3 SR11, Table 1: a SUM entry without COLUMN
      *> has no BLANK WHEN ZERO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D483.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d483.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       01  Y PIC X.
       REPORT SECTION.
       RD  R1 CONTROL FINAL PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "A".
       01  TYPE CF FINAL.
           02  LINE PLUS 1.
<<             03  PIC 9 SUM N BLANK ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
