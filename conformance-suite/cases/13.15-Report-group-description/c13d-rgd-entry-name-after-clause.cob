      *>--- conformance-case
      *> id: c13d-rgd-entry-name-after-clause
      *> rules: [SR-13.15.3-2, 2014-SR-13.15.2-2, 2002-SR-13.13.2-2,
      *>     1985-SR-XIII.3.9.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-rgd-entry-name-after-clause-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR2: the entry-name clause shall immediately
      *> follow the level-number. The data-name RI is written after the
      *> PICTURE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D452.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d452.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
<<             03  COLUMN 1 PIC X RI VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
