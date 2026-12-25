      *>--- conformance-case
      *> id: const-figurative-arithmetic-operand
      *> rules: [2002-SR-13.9.2-6, 2014-SR-13.10.2-6, SR-13.10.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: const-figurative-arithmetic-operand-ok
      *> source-format: fixed
      *>---
      *> §2023:13.10.3 SR6 (§2002:13.9.2 SR6): no literal in the arithmetic
      *> expression of a constant entry shall be a figurative constant.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNFIGOP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  K CONSTANT AS ZERO + 1.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
