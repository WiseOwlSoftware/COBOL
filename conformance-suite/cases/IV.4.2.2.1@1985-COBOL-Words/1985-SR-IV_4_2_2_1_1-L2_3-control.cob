      *>--- conformance-case
      *> id: 1985-SR-IV_4_2_2_1_1-L2_3-control
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.3, 1985-SR-IV.4.2.2.1.1-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_4_2_2_1_1-L2_3: the same program
      *> with two words in place of the one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS03-CLASS-DATA-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS ZQ IS "A" THRU "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ZD PIC X VALUE "Z".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "OK".
           STOP RUN.
