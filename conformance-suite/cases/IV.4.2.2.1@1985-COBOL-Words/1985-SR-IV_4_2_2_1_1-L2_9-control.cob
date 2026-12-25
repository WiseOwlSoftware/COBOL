      *>--- conformance-case
      *> id: 1985-SR-IV_4_2_2_1_1-L2_9-control
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.9, 1985-SR-IV.4.2.2.1.1-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_4_2_2_1_1-L2_9: the same program
      *> with two words in place of the one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS09-PARA-SECTION-C.
       PROCEDURE DIVISION.
       ZQ SECTION.
       ZP.
           DISPLAY "OK".
           STOP RUN.
