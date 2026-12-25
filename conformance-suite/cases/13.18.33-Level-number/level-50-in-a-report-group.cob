      *>--- conformance-case
      *> id: level-50-in-a-report-group
      *> rules: [2002-SR-13.16.31.2-4, 2014-SR-13.18.33.2-4,
      *>    SR-13.18.33.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: level-50-in-a-report-group-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.33.3 SR4 (§2002:13.16.31.2 SR4, §2014:13.18.33.2
      *> SR4): "Report group description entries that are subordinate to
      *> an RD entry shall have level-numbers with the values 1 through
      *> 49."
      *> The entry of the line has level 50, the first number after the
      *> range. The control has 49.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGLV50.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "rglv50.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  DL TYPE DE.
<<         50  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
