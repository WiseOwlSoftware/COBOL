      *>--- conformance-case
      *> id: c13r-source-fixed-length-group-legal
      *> rules: [2014-SR-13.18.53.2-8, SR-13.18.53.3-8]
      *> accept: {from: 2014}
      *> requires: [A.4.5, A.4.11]
      *> source-format: fixed
      *>---
      *> The nearest legal form of the rule whose violation is the
      *> flagged test c13r-source-variable-length-group-flagged: that
      *> test is this program with the SOURCE operand changed. VG is a
      *> variable-length group, FG a fixed-length one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RSVL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13rsrv.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  FG.
           05 FD1 PIC X(2) VALUE "AB".
       01  VG.
           05 VD PIC X DYNAMIC LENGTH.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) SOURCE IS FG.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
