      *>--- conformance-case
      *> id: 1985-SR-IV_4_2_2_1_1-L2_2-control
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.2, 1985-SR-IV.4.2.2.1.1-p4]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_4_2_2_1_1-L2_2: the same program
      *> with two words in place of the one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS02-CD-DATA-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ZD PIC X VALUE "Z".
       COMMUNICATION SECTION.
       CD  ZQ FOR INPUT
           SYMBOLIC QUEUE IS Q1.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "OK".
           STOP RUN.
