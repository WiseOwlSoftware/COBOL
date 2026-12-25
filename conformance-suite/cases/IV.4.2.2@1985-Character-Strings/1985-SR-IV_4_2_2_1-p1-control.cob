      *>--- conformance-case
      *> id: 1985-SR-IV_4_2_2_1-p1-control
      *> rules: [1985-SR-IV.4.2.2.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_4_2_2_1-p1: the data-name has 30
      *> characters.
      *> Fails if a word of the greatest length is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W30REF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A23456789-123456789-123456789A
               PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "DONE".
           STOP RUN.
