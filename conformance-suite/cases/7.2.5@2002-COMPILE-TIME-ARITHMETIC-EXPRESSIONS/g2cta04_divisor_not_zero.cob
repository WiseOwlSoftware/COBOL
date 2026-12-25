      *>--- conformance-case
      *> id: g2cta04_divisor_not_zero
      *> rules: [2002-SR-7.2.5.1-1, 2014-SR-7.3.5.1-1,
      *>    2014-SR-13.10.2-7, SR-7.3.6.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2cta04_division_by_zero_refused: the divisor is an
      *> expression whose value is one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CTA04K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT AS 4 / (2 - 1).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF K = 4 DISPLAY "FOUR" ELSE DISPLAY "WRONG" END-IF
           STOP RUN.
