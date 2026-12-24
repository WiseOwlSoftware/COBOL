      *>--- conformance-case
      *> id: suite02-justified-without-column-control
      *> rules: [2002-SR-13.13.2-15, 2014-FMT-13.4.1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> The control of suite02-justified-without-column-flagged: the
      *> program with a COLUMN clause in the entry. It displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3JUC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "TW3JUC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-C PIC X(5) VALUE "ABC".
       REPORT SECTION.
       RD  R1.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  G2 COLUMN 20 PIC X(5) SOURCE WS-C JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
