      *>--- conformance-case
      *> id: c13d-rgd-four-levels
      *> rules: [1985-SR-XIII.3.9.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: c13d-rgd-four-levels-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.9.3 SR4: a report group description has at most
      *> three hierarchic levels. The marked entry makes a fourth.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D474.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d474.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
<<             03  G2.
                   04  COLUMN 1 PIC X VALUE "A".
               03  COLUMN 3 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
