      *>--- conformance-case
      *> id: c13d-rgd-group-referenced
      *> rules: [SR-13.15.3-7, 2014-SR-13.15.2-7, 2002-SR-13.13.2-7,
      *>     1985-SR-XIII.3.9.3-5]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-rgd-group-referenced-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR7 (§1985:XIII.3.9.3 SR5): a report group name
      *> shall be referenced only where the rule lists. A MOVE sends
      *> the group DET.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D475.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d475.prt".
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
               03  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE DET TO Y
           DISPLAY "OK"
           STOP RUN.
