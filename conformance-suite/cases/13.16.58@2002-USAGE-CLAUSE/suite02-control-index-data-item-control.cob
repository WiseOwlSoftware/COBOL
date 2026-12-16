      *>--- conformance-case
      *> id: suite02-control-index-data-item-control
      *> rules: [2002-SR-13.16.58.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of suite02-control-index-data-item-flagged: the
      *> program with the CONTROL clause naming the numeric item WS-
      *> CTL. It displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3CIC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "TW3CIC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-IX USAGE INDEX.
       01  WS-CTL PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1
           CONTROL IS WS-CTL.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "A".
           05  COLUMN 3 PIC 9 SOURCE WS-CTL.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
