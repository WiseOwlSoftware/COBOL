      *>--- conformance-case
      *> id: source-two-fixed-length-groups
      *> rules: [2014-SR-13.18.53.2-8, SR-13.18.53.3-8]
      *> accept: {from: 2014}
      *> requires: [A.4.5, A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> source-second-operand-a-variable-length-group:
      *> both operands are groups of fixed length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCLIVGC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "SRCLIVGC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  FG.
           05  FD1 PIC X(2) VALUE "AB".
       01  FH.
           05  FD2 PIC X(2) VALUE "CD".
       01  VG.
           05  VD PIC X DYNAMIC LENGTH.
       REPORT SECTION.
       RD  R1.
       01  TYPE DE LINE PLUS 1.
           03  COLUMNS ARE 1 5 PIC X(2) SOURCES ARE FG FH.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
