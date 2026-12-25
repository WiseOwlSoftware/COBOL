      *>--- conformance-case
      *> id: pb1364-when-after-match-arithmetic-formation
      *> rules: [SR-7.3.13.3-14, 2014-SR-7.3.10.2-14,
      *>    2002-SR-7.2.10.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate_directives_with_a_when_behind_the_true_one
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR14 (§2014:7.3.10.2, §2002:7.2.10.2):
      *> arithmetic-expression-2 "shall be formed in accordance with
      *> 7.3.6, Compile-time arithmetic expressions", which allows no
      *> exponentiation.
      *> The WHEN phrase before it is already true, and the rule holds
      *> for this one too.
      *> Fails if the marked line is accepted in silence: a compiler
      *> that reads the operands of the WHEN phrases only until one is
      *> true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVBEHIND.
       PROCEDURE DIVISION.
       >>DEFINE V AS 1
       MAIN-P.
       >>EVALUATE 1
       >>WHEN 1
           DISPLAY "NUMERIC ONE"
<<     >>WHEN 2 ** 1
           DISPLAY "NUMERIC TWO"
       >>END-EVALUATE
       >>EVALUATE B"1"
       >>WHEN B"1"
           DISPLAY "BOOLEAN ONE"
       >>WHEN B"1" B-AND B"0"
           DISPLAY "BOOLEAN ZERO"
       >>END-EVALUATE
       >>EVALUATE TRUE
       >>WHEN V = 1
           DISPLAY "V ONE"
       >>WHEN V = 2
           DISPLAY "V TWO"
       >>END-EVALUATE
           STOP RUN.
