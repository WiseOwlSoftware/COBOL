      *>--- conformance-case
      *> id: 2014-SR-13_18_35_2-9-control
      *> rules: [2014-SR-13.18.35.2-9, 2002-SR-13.16.33.2-9,
      *>    SR-13.18.35.3-9]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_35_2-9-later-absolute: both LINE
      *> clauses are relative.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N9B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "r.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  CX PIC X VALUE "A".
       REPORT SECTION.
       RD  R1 CONTROL IS CX PAGE LIMIT IS 20 LINES.
       01  CH1 TYPE CH CX OR PAGE.
           03  LINE PLUS 1 PRESENT WHEN CX = "A".
               05  COLUMN 1 PIC X VALUE "H".
           03  LINE PLUS 1 PRESENT WHEN CX = "B".
               05  COLUMN 1 PIC X VALUE "I".
       01  DL TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT
           INITIATE R1
           TERMINATE R1
           CLOSE PRT
           DISPLAY "ACCEPTED"
           STOP RUN.
