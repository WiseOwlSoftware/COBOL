      *>--- conformance-case
      *> id: c13d-occurs-report-depending-followed-control
      *> rules: [SR-13.18.38.3-27, 2014-SR-13.18.38.2-27,
      *>     2002-SR-13.16.36.2-24, 2002-SR-13.16.36.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-report-depending-followed: the
      *> same program with the violation removed. It compiles and
      *> prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D439C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d439.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X OCCURS 1 TO 3 DEPENDING N STEP 2
                   VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
