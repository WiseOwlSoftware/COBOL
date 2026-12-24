      *>--- conformance-case
      *> id: literals_in_a_define_directive
      *> rules: [SR-7.3.3-10, 2014-SR-7.3.2-10, 2002-SR-7.2.2-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.3 SR10 (§2014:7.3.2 SR10, §2002:7.2.2 SR10): "A
      *> literal in a compiler directive shall not be specified as a
      *> concatenation expression, a figurative constant, or a
      *> floating-point numeric literal." Here the literals are plain
      *> ones.
      *> The control of pb807-define-directive-concatenation,
      *> figurative-constant-in-a-define-directive,
      *> floating-point-literal-in-a-define-directive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFLITS.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE A AS "AB"
       >>DEFINE B AS 0
       >>DEFINE C AS 100
       >>IF A = "AB"
           DISPLAY "AB"
       >>END-IF
       >>IF B = 0
           DISPLAY "ZERO"
       >>END-IF
       >>IF C = 100
           DISPLAY "HUNDRED"
       >>END-IF
           STOP RUN.
