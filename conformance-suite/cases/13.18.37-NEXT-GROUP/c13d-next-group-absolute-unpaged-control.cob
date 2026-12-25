      *>--- conformance-case
      *> id: c13d-next-group-absolute-unpaged-control
      *> rules: [SR-13.18.37.3-3, 2014-SR-13.18.37.2-3,
      *>     2002-SR-13.16.35.2-3, 1985-SR-XIII.3.16.3-3]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of c13d-next-group-absolute-unpaged: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D494C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d494.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  DET TYPE DE
           NEXT GROUP PLUS 7.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
