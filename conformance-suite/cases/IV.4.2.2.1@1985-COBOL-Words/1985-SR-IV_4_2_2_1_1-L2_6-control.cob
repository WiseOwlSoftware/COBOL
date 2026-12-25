      *>--- conformance-case
      *> id: 1985-SR-IV_4_2_2_1_1-L2_6-control
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.6, 1985-SR-IV.4.2.2.1.1-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_4_2_2_1_1-L2_6: the same program
      *> with two words in place of the one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS06-INDEX-DATA-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1.
           05  E1 PIC X OCCURS 2 INDEXED BY ZQ.
       01  ZD PIC X VALUE "Z".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "OK".
           STOP RUN.
