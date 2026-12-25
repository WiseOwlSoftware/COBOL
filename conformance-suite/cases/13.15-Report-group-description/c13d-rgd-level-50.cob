      *>--- conformance-case
      *> id: c13d-rgd-level-50
      *> rules: [SR-13.15.3-3, 2014-SR-13.15.2-3, 2002-SR-13.13.2-3,
      *>     1985-SR-XIII.3.9.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-rgd-level-50-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR3: a level-number shall be an integer from 1
      *> through 49. The elementary entry has level 77.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D453.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d453.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
<<     77  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
