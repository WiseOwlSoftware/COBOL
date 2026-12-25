      *>--- conformance-case
      *> id: floating-point-literal-in-a-define-directive
      *> rules: [SR-7.3.3-10, 2014-SR-7.3.2-10, 2002-SR-7.2.2-10,
      *>    SR-7.3.6.2-1, 2014-SR-7.3.5.1-1, 2002-SR-7.2.5.1-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: literals_in_a_define_directive
      *> source-format: fixed
      *>---
      *> §2023:7.3.3 SR10 (§2014:7.3.2 SR10, §2002:7.2.2 SR10): "A
      *> literal in a compiler directive shall not be specified as a
      *> concatenation expression, a figurative constant, or a
      *> floating-point numeric literal." The marked line has a
      *> floating-point numeric literal.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFLITS.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE A AS "AB"
       >>DEFINE B AS 0
<<     >>DEFINE C AS 1.0E2
       >>IF A = "AB" AND B = 0 AND C = 100
           DISPLAY "ALL THREE"
       >>END-IF
           STOP RUN.
