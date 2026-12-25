      *>--- conformance-case
      *> id: c13d-next-group-in-report-footing-control
      *> rules: [SR-13.18.37.3-4, 2014-SR-13.18.37.2-4,
      *>     2002-SR-13.16.35.2-4, 1985-SR-XIII.3.16.3-5]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of c13d-next-group-in-report-footing: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D496C.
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
           .
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "F".
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
