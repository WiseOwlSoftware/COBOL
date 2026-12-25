      *>--- conformance-case
      *> id: 2014-SR-13_18_14_2-3-ok
      *> rules: [SR-13.18.14.3-3, 2014-SR-13.18.14.2-3,
      *>    2002-SR-13.16.14.2-3]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_14_2-3: the same program without the
      *> violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C27D94F05B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "r.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 20 COLUMNS.
       01  D1 TYPE DE.
           03  LINE PLUS 1.
               05.
                   07  COLUMN 5 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
