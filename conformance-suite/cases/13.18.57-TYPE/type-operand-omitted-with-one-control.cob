      *>--- conformance-case
      *> id: type-operand-omitted-with-one-control
      *> rules: [2002-SR-13.16.55.2-11, 2014-SR-13.18.57.2-11,
      *>    SR-13.18.57.3-11]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> type-operand-omitted-with-no-control-clause-flagged: the CONTROL
      *> clause has exactly one operand, CX, so the operand of the
      *> CONTROL FOOTING may be left out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYONCTL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "TYONCTL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  CX PIC X VALUE "A".
       REPORT SECTION.
       RD  R1 CONTROL IS CX. 01 TYPE CF LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "F".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
