      *>--- conformance-case
      *> id: g2cta03_floating_literal_refused
      *> rules: [2002-SR-7.2.5.1-1, 2014-SR-7.3.5.1-1,
      *>    2014-SR-13.10.2-7, SR-7.3.6.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2cta03_fixed_point_operands
      *> source-format: fixed
      *>---
      *> §2023:7.3.6.2 SR1 b (§2014:7.3.5.1, §2002:7.2.5.1): "All
      *> operands shall be fixed-point numeric literals or arithmetic
      *> expressions in which all operands are fixed-point numeric
      *> literals." 1.0E2 is a floating-point numeric literal, an
      *> operand of an arithmetic expression.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CTA03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 K CONSTANT AS 1.0E2 + 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF K = 101 DISPLAY "101" ELSE DISPLAY "WRONG" END-IF
           STOP RUN.
