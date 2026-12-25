      *>--- conformance-case
      *> id: 1985-SR-IV_4_2_2_1_1-L2_11-control
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.11, 1985-SR-IV.4.2.2.1.1-p4]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_4_2_2_1_1-L2_11: the same program
      *> with two words in place of the one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS11-REPORT-DATA-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DS11C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 REPORT IS ZQ.
       WORKING-STORAGE SECTION.
       01  ZD PIC X VALUE "Z".
       REPORT SECTION.
       RD  ZQ.
       01  TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "OK".
           STOP RUN.
