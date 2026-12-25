      *>--- conformance-case
      *> id: c13d-next-group-footing-relative-range
      *> rules: [SR-13.18.37.3-7, 2014-SR-13.18.37.2-7,
      *>     2002-SR-13.16.35.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-next-group-footing-relative-range-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.37.3 SR7 b): in a page footing the minimum last
      *> line number plus integer-2 shall not exceed the page limit,
      *> here 25 plus 6 against 30.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D502.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d502.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES FIRST DETAIL 5 FOOTING 20.
       01  F TYPE PF
<<         NEXT GROUP PLUS 6.
           02  LINE 25 COLUMN 1 PIC X VALUE "F".
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
