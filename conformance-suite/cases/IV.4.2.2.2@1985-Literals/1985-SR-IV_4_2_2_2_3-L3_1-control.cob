      *>--- conformance-case
      *> id: 1985-SR-IV_4_2_2_2_3-L3_1-control
      *> rules: [1985-SR-IV.4.2.2.2.3-L3.1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_4_2_2_2_3-L3_1: the same program
      *> with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITTEST-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
       P1.
           ADD ZERO TO X.
           IF X = 5 DISPLAY "OK".
           STOP RUN.
