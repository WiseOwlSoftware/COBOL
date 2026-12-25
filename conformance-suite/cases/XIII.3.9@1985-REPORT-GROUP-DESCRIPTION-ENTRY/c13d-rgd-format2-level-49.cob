      *>--- conformance-case
      *> id: c13d-rgd-format2-level-49
      *> rules: [1985-SR-XIII.3.9.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: c13d-rgd-format2-level-49-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.9.3 SR3: a format 2 entry has a level-number
      *> from 02 to 48. The marked line entry has level 49.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D471.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d471.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
<<         49  LINE PLUS 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
