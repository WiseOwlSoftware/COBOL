      *>--- conformance-case
      *> id: 2014-SR-13_18_35_2-9-control
      *> rules: [2014-SR-13.18.35.2-9]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.35.2 SR9: the accepted form. The program must
      *> translate and run at 2014 and print the lines of its .out.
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
