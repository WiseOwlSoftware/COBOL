      *>--- conformance-case
      *> id: controls-third-operand-repeats-the-first-control
      *> rules: [SR-13.18.16.3-6, 2014-SR-13.18.16.2-6,
      *>    2002-SR-13.16.15.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of controls-third-operand-repeats-the-first: the
      *> same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLKBK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "ctlkbk.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-A PIC X VALUE "A".
       01  KB PIC X VALUE "B".
       01  KC PIC X VALUE "C".
       REPORT SECTION.
       RD  R1 CONTROLS ARE W-A KB KC PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X SOURCE W-A.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE RPT
           DISPLAY "DONE"
           STOP RUN.
