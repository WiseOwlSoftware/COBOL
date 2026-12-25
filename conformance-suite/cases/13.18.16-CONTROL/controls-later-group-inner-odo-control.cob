      *>--- conformance-case
      *> id: controls-later-group-inner-odo-control
      *> rules: [SR-13.18.16.3-5, 2014-SR-13.18.16.2-5,
      *>    2002-SR-13.16.15.2-5]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of controls-later-group-inner-odo: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLODO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "ctlodo.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-A PIC X VALUE "A".
       01  N PIC 9 VALUE 2.
       01  G.
           05  H.
               10  T PIC X OCCURS 3 TIMES.
       REPORT SECTION.
       RD  R1 CONTROLS ARE W-A G PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X SOURCE W-A.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO G
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE RPT
           DISPLAY "DONE"
           STOP RUN.
