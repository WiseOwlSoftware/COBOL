      *>--- conformance-case
      *> id: c13d-rgd-line-in-line
      *> rules: [SR-13.15.3-8, 2014-SR-13.15.2-8, 2002-SR-13.13.2-8,
      *>     1985-SR-XIII.3.9.3-9]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-rgd-line-in-line-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR8: no entry with a LINE clause shall be
      *> subordinate to another entry with a LINE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D459.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d459.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
<<             03  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
