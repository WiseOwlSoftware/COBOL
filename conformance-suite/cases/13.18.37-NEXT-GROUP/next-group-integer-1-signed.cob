      *>--- conformance-case
      *> id: next-group-integer-1-signed
      *> rules: [2002-SR-13.16.35.2-1, 2014-SR-13.18.37.2-1,
      *>    SR-13.18.37.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: next-group-integer-1-signed-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.37.3 SR1 (§2002:13.16.35.2 SR1, §2014:13.18.37.2
      *> SR1): "Integer-1 and integer-2 shall be unsigned." Integer-1
      *> has a sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NXTSGN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d491.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES FIRST DETAIL 5 FOOTING 20.
       01  DET TYPE DE
<<         NEXT GROUP -20.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
