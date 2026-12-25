      *>--- conformance-case
      *> id: open-report-file-input
      *> rules: [2002-SR-14.8.26.2-1, 2014-SR-14.9.26.2-1,
      *>    SR-14.9.27.3-1, 1985-SR-XIII.4.5.3-1]
      *> requires: [A.4.11]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: open-report-file-input-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPRPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "oprpt.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         OPEN INPUT F.
           DISPLAY "DONE".
           STOP RUN.
