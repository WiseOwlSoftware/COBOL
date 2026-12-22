      *>--- conformance-case
      *> id: 2014-SR-13_18_35_2-5-control
      *> rules: [2014-SR-13.18.35.2-5]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.35.2 SR5: the accepted form. The program must
      *> translate and run at 2014 and print the lines of its .out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "r.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DE.
           03  LINE PLUS 1 PRESENT WHEN WS-ON = 1.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE PLUS 6 PRESENT WHEN WS-ON = 2.
               05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT
           INITIATE R1
           TERMINATE R1
           CLOSE PRT
           DISPLAY "ACCEPTED"
           STOP RUN.
