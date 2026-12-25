      *>--- conformance-case
      *> id: report-group-level-00
      *> rules: [SR-13.15.3-3, 2014-SR-13.15.2-3, 2002-SR-13.13.2-3,
      *>    1985-SR-XIII.3.9.3-3, 1985-SR-XIII.3.14.3-2,
      *>    2002-SR-13.16.31.2-4, 2014-SR-13.18.33.2-4, SR-13.18.33.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-rgd-level-50-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR3 (§2014:13.15.2 SR3, §2002:13.13.2 SR3 and
      *> §1985:XIII.3.9.3 SR3 the same): "Level-number shall be any
      *> integer from 1 through 49." The level-number of the marked
      *> entry is 00. Fails if it is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ARL0.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "r7arl0.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
<<             00  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
