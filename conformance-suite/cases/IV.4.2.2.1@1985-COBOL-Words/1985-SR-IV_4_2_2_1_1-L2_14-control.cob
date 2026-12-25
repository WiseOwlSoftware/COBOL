      *>--- conformance-case
      *> id: 1985-SR-IV_4_2_2_1_1-L2_14-control
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.14, 1985-SR-IV.4.2.2.1.1-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_4_2_2_1_1-L2_14: the same program
      *> with two words in place of the one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS14-SYMBOLIC-DATA-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS ZQ IS 66.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ZD PIC X VALUE "Z".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "OK".
           STOP RUN.
