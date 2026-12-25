      *>--- conformance-case
      *> id: g2cta04_division_by_zero_refused
      *> rules: [2002-SR-7.2.5.1-1, 2014-SR-7.3.5.1-1,
      *>    2014-SR-13.10.2-7, SR-7.3.6.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2cta04_divisor_not_zero
      *> source-format: fixed
      *>---
      *> §2023:7.3.6.2 SR1 c): "The expression shall be specified in such a
      *> way that a division by zero cannot occur." §2014:7.3.5.1 SR1 c)
      *> and §2002:7.2.5.1 SR1 c) say the same with "does not occur".
      *> The divisor is an expression whose value is zero.
      *> Fails if only a divisor written 0 is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CTA04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 K CONSTANT AS 4 / (2 - 2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF K = 4 DISPLAY "FOUR" ELSE DISPLAY "WRONG" END-IF
           STOP RUN.
