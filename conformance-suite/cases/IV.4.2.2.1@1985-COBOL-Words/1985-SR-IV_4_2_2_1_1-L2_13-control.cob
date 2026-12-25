      *>--- conformance-case
      *> id: 1985-SR-IV_4_2_2_1_1-L2_13-control
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.13, 1985-SR-IV.4.2.2.1.1-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_4_2_2_1_1-L2_13: the same program
      *> with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS13-SECTION-DATA-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ZD PIC X VALUE "Z".
       PROCEDURE DIVISION.
       ZQ SECTION.
       P0.
           DISPLAY "NO".
           STOP RUN.
