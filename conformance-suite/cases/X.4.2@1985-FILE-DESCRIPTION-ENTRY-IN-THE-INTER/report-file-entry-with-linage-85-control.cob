      *>--- conformance-case
      *> id: report-file-entry-with-linage-85-control
      *> rules: [1985-SR-X.4.2.3-3]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of report-file-entry-with-linage-85: the entry of
      *> the report file has the clauses of format 3 alone
      *> (§1985:X.4.2.3 SR3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609FDC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "M609FDC.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 60.
       01  DL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
