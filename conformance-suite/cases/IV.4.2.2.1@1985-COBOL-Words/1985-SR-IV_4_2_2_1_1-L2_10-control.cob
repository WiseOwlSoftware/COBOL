      *>--- conformance-case
      *> id: 1985-SR-IV_4_2_2_1_1-L2_10-control
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.10, 1985-SR-IV.4.2.2.1.1-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_4_2_2_1_1-L2_10: the same program
      *> with two words in place of the one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS10-PROGRAM-DATA-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ZQ PIC X VALUE "Z".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "OK".
           STOP RUN.
