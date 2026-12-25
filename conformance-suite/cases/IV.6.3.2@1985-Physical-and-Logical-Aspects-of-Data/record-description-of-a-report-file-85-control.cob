      *>--- conformance-case
      *> id: record-description-of-a-report-file-85-control
      *> rules: [1985-SR-IV.6.3.2.1-p2]
      *> accept: [85]
      *> source-format: fixed
      *> requires: [A.4.11]
      *>---
      *> The control of record-description-of-a-report-file-85: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTREC-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RPTREC-C.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  DL TYPE DETAIL LINE PLUS 1.
           02 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
