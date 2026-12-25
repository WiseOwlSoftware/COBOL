      *>--- conformance-case
      *> id: c13n2-sum-reset-refmod-not-literal-ok
      *> rules: [SR-13.18.54.3-8, 2014-SR-13.18.54.2-8,
      *>    2002-SR-13.16.52.2-7]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of c13n2-sum-reset-refmod-not-literal: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2291E58B7.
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
       RD R-1 CONTROLS ARE FINAL CX(1:3).
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS WS-SRC.
       01 TYPE CF CX(1:3) LINE PLUS 1.
          02 COLUMN 1 PIC 999 SUM WS-SRC RESET ON FINAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
