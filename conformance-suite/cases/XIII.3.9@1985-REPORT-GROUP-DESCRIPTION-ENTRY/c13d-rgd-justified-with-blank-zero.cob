      *>--- conformance-case
      *> id: c13d-rgd-justified-with-blank-zero
      *> rules: [1985-SR-XIII.3.9.3-11]
      *> flag: {kind: syntax, at: [85]}
      *> control: c13d-rgd-justified-with-blank-zero-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.9.3 SR11, Table 1: no combination has both
      *> JUSTIFIED and BLANK WHEN ZERO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D482.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d482.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       01  Y PIC X.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
<<             03  COLUMN 1 PIC 9 SOURCE N JUSTIFIED BLANK ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
