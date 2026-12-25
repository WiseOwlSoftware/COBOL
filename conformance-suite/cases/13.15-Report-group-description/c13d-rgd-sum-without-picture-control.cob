      *>--- conformance-case
      *> id: c13d-rgd-sum-without-picture-control
      *> rules: [SR-13.15.3-12, 2014-SR-13.15.2-12, 2002-SR-13.13.2-12,
      *>    1985-SR-XIII.3.9.3-11, 2002-FMT-13.12.1, 2014-FMT-13.14.1,
      *>    1985-FMT-XIII.3.7.2, 2002-FMT-13.16.15.1,
      *>    2014-FMT-13.18.16.1, FMT-13.18.16.2]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of c13d-rgd-sum-without-picture: the same program
      *> with the violation removed. It compiles and prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D463C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d463.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       01  X PIC X VALUE "A".
       REPORT SECTION.
       RD  R1 CONTROL FINAL PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       01  TYPE CF FINAL.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 SUM N.
               03  COLUMN 3 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
