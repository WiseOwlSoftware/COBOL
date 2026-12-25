      *>--- conformance-case
      *> id: c13n2-sum-reset-not-a-control-ok
      *> rules: [SR-13.18.54.3-8, 2014-SR-13.18.54.2-8,
      *>    2002-SR-13.16.52.2-7, 1985-SR-XIII.3.19.3-4]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of c13n2-sum-reset-not-a-control: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C28A546AD8.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13n2sum.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 CX     PIC X(6) VALUE SPACES.
       01 CY     PIC X(3) VALUE SPACES.
       01 WS-SRC PIC 99 VALUE 7.
       01 WS-P   PIC 9 VALUE 1.
       REPORT SECTION.
       RD R-1 CONTROLS ARE FINAL CX.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS WS-SRC.
       01 TYPE CF CX LINE PLUS 1.
          02 COLUMN 1 PIC 999 SUM WS-SRC RESET ON FINAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
