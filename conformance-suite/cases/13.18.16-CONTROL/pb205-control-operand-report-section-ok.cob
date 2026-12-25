      *>--- conformance-case
      *> id: pb205-control-operand-report-section-ok
      *> rules: [2002-SR-13.16.15.2-2, 2014-SR-13.18.16.2-2, SR-13.18.16.3-2,
      *>    1985-SR-XIII.3.7.3-1]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of pb205-control-operand-report-section:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB205N3-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "PB205N3-C.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1 CONTROL IS WS-SRC.
       01 DET-A TYPE DE LINE PLUS 1.
          02 RS-ITEM COLUMN 1 PIC 99 SOURCE IS WS-SRC.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
