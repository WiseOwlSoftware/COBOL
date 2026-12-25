      *>--- conformance-case
      *> id: 1985-SR-IV_4_2_2_1_1-L2_5-control
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.5, 1985-SR-IV.4.2.2.1.1-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_4_2_2_1_1-L2_5: the same program
      *> with two words in place of the one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS05-FILE-DATA-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ZQ ASSIGN TO "DS05C.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  ZQ.
       01  R1 PIC X.
       WORKING-STORAGE SECTION.
       01  ZD PIC X.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "OK".
           STOP RUN.
