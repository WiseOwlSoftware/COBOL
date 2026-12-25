      *>--- conformance-case
      *> id: 1985-SR-IV_6_4_1_2-p4-control
      *> rules: [1985-SR-IV.6.4.1.2-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_6_4_1_2-p4: the same program with
      *> the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R01BAD-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           DISPLAY "BAD".
           STOP RUN.
