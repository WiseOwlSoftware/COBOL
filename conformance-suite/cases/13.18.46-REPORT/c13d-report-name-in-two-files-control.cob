      *>--- conformance-case
      *> id: c13d-report-name-in-two-files-control
      *> rules: [SR-13.18.46.3-2, 2014-SR-13.18.46.2-2,
      *>     2002-SR-13.16.44.2-2, 1985-SR-XIII.3.3.3-2]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of c13d-report-name-in-two-files: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D532C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "c13d532a.prt".
           SELECT P2 ASSIGN TO "c13d532b.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1 REPORT IS R1.
       FD  P2 REPORT IS R2.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       RD  R2.
       01  D2 TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
