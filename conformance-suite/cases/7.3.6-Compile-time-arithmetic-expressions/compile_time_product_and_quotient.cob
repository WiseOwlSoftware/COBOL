      *>--- conformance-case
      *> id: compile_time_product_and_quotient
      *> rules: [SR-7.3.6.2-1, 2014-SR-7.3.5.1-1, 2002-SR-7.2.5.1-1,
      *>    SR-7.3.11.3-3, 2014-SR-7.3.9.2-3, 2002-SR-7.2.9.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.6.2 SR1, §2014:7.3.5.1 SR1 and §2002:7.2.5.1 SR1: an
      *> expression without exponentiation, of fixed-point numeric
      *> literals, whose division is not by zero. The control of
      *> exponentiation-in-a-define-directive and of
      *> division-by-zero-in-a-define-directive.
      *> Fails if a directive is refused or its value is another one: a
      *> line of the output is then missing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTPQ.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 2 * 3
       >>DEFINE W AS 6 / 2
       >>IF V = 6
           DISPLAY "SIX"
       >>END-IF
       >>IF W = 3
           DISPLAY "THREE"
       >>END-IF
           STOP RUN.
