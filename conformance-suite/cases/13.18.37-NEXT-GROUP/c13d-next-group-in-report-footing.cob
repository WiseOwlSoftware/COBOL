      *>--- conformance-case
      *> id: c13d-next-group-in-report-footing
      *> rules: [SR-13.18.37.3-4, 2014-SR-13.18.37.2-4,
      *>     2002-SR-13.16.35.2-4, 1985-SR-XIII.3.16.3-5]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-next-group-in-report-footing-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.37.3 SR4: the NEXT GROUP clause shall not be
      *> specified in a report footing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D496.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d496.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES FIRST DETAIL 5 FOOTING 20.
       01  F TYPE RF
<<         NEXT GROUP PLUS 1.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "F".
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
