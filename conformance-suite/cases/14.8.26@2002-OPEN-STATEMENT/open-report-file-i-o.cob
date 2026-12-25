      *>--- conformance-case
      *> id: open-report-file-i-o
      *> rules: [2002-SR-14.8.26.2-1, 2014-SR-14.9.26.2-1,
      *>    SR-14.9.27.3-1]
      *> requires: [A.3-32, A.4.11]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: open-report-file-input-control
      *>---
      *> The leg of §2002:14.8.26.2 SR1, §2014:14.9.26.2 SR1,
      *> §2023:14.9.27.3 SR1: the I-O phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPRPIO.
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
<<         OPEN I-O F.
           DISPLAY "DONE".
           STOP RUN.
