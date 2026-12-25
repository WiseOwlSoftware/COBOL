      *>--- conformance-case
      *> id: 1985-SR-IV_4_2_2_1_1-L2_15-control
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.15, 1985-SR-IV.4.2.2.1.1-p4]
      *> accept: [85]
      *> files: [ZQ.cpy]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_4_2_2_1_1-L2_15: the same program
      *> with two words in place of the one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS15-TEXT-DATA-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ZD PIC X VALUE "Z".
       PROCEDURE DIVISION.
       P0.
           COPY ZQ.
           STOP RUN.
