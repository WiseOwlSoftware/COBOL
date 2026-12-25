      *>--- conformance-case
      *> id: c13d-next-group-next-page-footing
      *> rules: [SR-13.18.37.3-5, 2014-SR-13.18.37.2-5,
      *>     2002-SR-13.16.35.2-5, 1985-SR-XIII.3.16.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-next-group-next-page-footing-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.37.3 SR5: the NEXT PAGE phrase shall not be
      *> specified in a page footing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D497.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d497.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES FIRST DETAIL 5 FOOTING 20.
       01  F TYPE PF
<<         NEXT GROUP NEXT PAGE.
           02  LINE 22 COLUMN 1 PIC X VALUE "F".
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
