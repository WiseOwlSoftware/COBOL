      *>--- conformance-case
      *> id: sum-upon-two-details
      *> rules: [2002-SR-13.16.52.2-6,
      *>    2014-SR-13.18.54.2-7, SR-13.18.54.3-7]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> sum-upon-second-operand-not-a-detail:
      *> both operands are details.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMUPCFC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "SUMUPCFC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99 VALUE 11.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
       01  DET-A TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "D=".
       01  DET-B TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "E=".
       01  CFT TYPE CF FINAL LINE PLUS 1.
           03  COLUMN 7 PIC 9(4) SUM WS-A UPON DET-A DET-B.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
