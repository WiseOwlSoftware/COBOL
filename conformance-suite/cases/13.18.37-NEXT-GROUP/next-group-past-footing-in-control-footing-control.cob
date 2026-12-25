      *>--- conformance-case
      *> id: next-group-past-footing-in-control-footing-control
      *> rules: [SR-13.18.37.3-6, 2014-SR-13.18.37.2-6,
      *>     2002-SR-13.16.35.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of next-group-past-footing-in-control-footing: the
      *> same program with the FOOTING integer itself, the last line
      *> the rule allows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGCFTC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ngcftc.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  K PIC X VALUE "K".
       REPORT SECTION.
       RD  R1 CONTROL IS K PAGE LIMIT 30 LINES FIRST DETAIL 5
           FOOTING 20.
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       01  FTG TYPE CF K
           NEXT GROUP 20.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
