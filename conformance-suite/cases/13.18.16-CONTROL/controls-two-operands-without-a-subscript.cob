      *>--- conformance-case
      *> id: controls-two-operands-without-a-subscript
      *> rules: [2014-SR-13.18.16.2-3, SR-13.18.16.3-3]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> controls-second-operand-subscripted:
      *> CT has no OCCURS clause and is written without a subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLSCNDC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "CTLSCNDC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  K PIC X VALUE "K".
       01  CG.
           05  CT PIC X.
       REPORT SECTION.
       RD  R1 CONTROLS ARE K CT.
       01  TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
