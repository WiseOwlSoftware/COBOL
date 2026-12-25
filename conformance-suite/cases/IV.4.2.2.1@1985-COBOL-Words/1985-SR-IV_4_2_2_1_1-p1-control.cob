      *>--- conformance-case
      *> id: 1985-SR-IV_4_2_2_1_1-p1-control
      *> rules: [1985-SR-IV.4.2.2.1.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_4_2_2_1_1-p1: the same program with
      *> the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEADHY-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AB                   PIC X VALUE "A".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "NO".
           STOP RUN.
