      *>--- conformance-case
      *> id: 1985-SR-IV_4_2_1-5-control
      *> rules: [1985-SR-IV.4.2.1-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_4_2_1-5: the same program with the
      *> violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QTEST-C.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "HI".
           STOP RUN.
