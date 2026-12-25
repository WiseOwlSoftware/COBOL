      *>--- conformance-case
      *> id: control-ref-mod-length-not-literal-ok
      *> rules: [2002-SR-13.16.15.2-4, 2014-SR-13.18.16.2-4,
      *>    SR-13.18.16.3-4]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of control-ref-mod-length-not-literal:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLRMLEN-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "CTLRMLEN-C.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  CX PIC X(6) VALUE SPACES.
       01  WS-N PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R-1 CONTROL IS CX(1:3).
       01  DET-A TYPE DE LINE PLUS 1.
           02 COLUMN 1 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
