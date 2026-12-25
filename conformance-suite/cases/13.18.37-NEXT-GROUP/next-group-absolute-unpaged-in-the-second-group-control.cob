      *>--- conformance-case
      *> id: next-group-absolute-unpaged-in-the-second-group-control
      *> rules: [1985-SR-XIII.3.16.3-3, 2002-SR-13.16.35.2-3,
      *>    2014-SR-13.18.37.2-3, SR-13.18.37.3-3]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> next-group-absolute-unpaged-in-the-second-group: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1022BC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M1022BC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DE LINE PLUS 1 NEXT GROUP PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       01  D2 TYPE DE LINE PLUS 1
           NEXT GROUP PLUS 7.
           02  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           GENERATE D2.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
