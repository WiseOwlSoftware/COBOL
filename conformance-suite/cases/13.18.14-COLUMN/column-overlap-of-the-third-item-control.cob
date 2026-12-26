      *>--- conformance-case
      *> id: column-overlap-of-the-third-item-control
      *> rules: [SR-13.18.14.3-8, 2014-SR-13.18.14.2-8,
      *>    2002-SR-13.16.14.2-8, 1985-SR-XIII.3.11.3-2]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of column-overlap-of-the-third-item: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1022AC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M1022AC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "A".
           03  COLUMN 3 PIC X(3) VALUE "BBB".
           03  COLUMN 6 PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
