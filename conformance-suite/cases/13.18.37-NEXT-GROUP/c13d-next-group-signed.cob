      *>--- conformance-case
      *> id: c13d-next-group-signed
      *> rules: [SR-13.18.37.3-1, 2014-SR-13.18.37.2-1,
      *>     2002-SR-13.16.35.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-next-group-signed-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.37.3 SR1: integer-1 and integer-2 shall be
      *> unsigned.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D493.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d493.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES FIRST DETAIL 5 FOOTING 20.
       01  DET TYPE DE
<<         NEXT GROUP PLUS -1.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
