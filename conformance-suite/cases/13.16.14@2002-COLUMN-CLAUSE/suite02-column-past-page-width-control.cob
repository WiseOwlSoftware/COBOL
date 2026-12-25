      *>--- conformance-case
      *> id: suite02-column-past-page-width-control
      *> rules: [2002-SR-13.16.14.2-6, 2002-GR-13.16.37.3-5,
      *>    2014-GR-13.18.39.3-5, GR-13.18.39.4-5]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of suite02-column-past-page-width-flagged: the
      *> program with the column number 997, whose three characters end
      *> at column 999. It displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3COC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "TW3COC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       REPORT SECTION.
       RD  R1.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 997 PIC X(3) VALUE "CCC".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
