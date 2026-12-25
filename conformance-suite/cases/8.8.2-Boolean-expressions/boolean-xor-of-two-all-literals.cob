      *>--- conformance-case
      *> id: boolean-xor-of-two-all-literals
      *> rules: [SR-8.8.2-4, 2014-SR-8.8.2-4, 2002-SR-8.8.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: SR-8_8_2-4
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 SR4 (§2014:8.8.2 SR4, §2002:8.8.2 SR4): "The two
      *> operands in a binary boolean operation shall not both be the
      *> figurative constant ALL literal." The operation is B-XOR. In
      *> the control one operand alone of B-XOR, B-OR and B-AND is ALL
      *> literal.
      *> Fails if the marked line is accepted in silence: a compiler
      *> that asks at B-AND alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103XOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BR PIC 1(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         COMPUTE BR = ALL B"10" B-XOR ALL B"01"
           DISPLAY "END"
           STOP RUN.
