      *>--- conformance-case
      *> id: control-second-name-with-inner-occurs-depending-ok
      *> rules: [2002-SR-13.16.15.2-5, 2014-SR-13.18.16.2-5,
      *>    SR-13.18.16.3-5]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of control-second-name-with-inner-occurs-depending:
      *> the table CT has a fixed number of occurrences.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTL2ODO-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "ctl2odo.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  NN PIC 9 VALUE 2.
       01  K  PIC X VALUE "K".
       01  CG.
           05  CS.
               10  CT PIC X(3) OCCURS 3.
       REPORT SECTION.
       RD  R-1 CONTROLS ARE K CG
           PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2.
       01  DET-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
