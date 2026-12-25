      *>--- conformance-case
      *> id: c13d-rgd-level-1-without-type
      *> rules: [SR-13.15.3-5, 2014-SR-13.15.2-5, 2002-SR-13.13.2-5,
      *>    1985-FMT-XIII.3.9.2, SR-13.8.5-p2, 2014-SR-13.8.4-p2,
      *>    2002-SR-13.7.4-p2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-rgd-level-1-without-type-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR5: the TYPE clause shall be specified in
      *> every level 1 entry. The second level 1 entry has none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D456.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d456.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "A".
<<     01  D2.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
