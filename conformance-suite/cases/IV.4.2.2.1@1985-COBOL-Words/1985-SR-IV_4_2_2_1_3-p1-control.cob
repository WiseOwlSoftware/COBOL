      *>--- conformance-case
      *> id: 1985-SR-IV_4_2_2_1_3-p1-control
      *> rules: [1985-SR-IV.4.2.2.1.3-p1, 1985-SR-IV.4.2.2.1-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_4_2_2_1_3-p1: the same program with
      *> the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P07RESV-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN".
           STOP RUN.
