      *>--- conformance-case
      *> id: compile_time_boolean_parentheses
      *> rules: [GR-7.3.7.3-1, 2014-GR-7.3.6.2-1, 2002-GR-7.2.6.2-1,
      *>    2002-SR-7.2.6.1-1, 2014-SR-7.3.6.1-1, SR-7.3.7.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.7.3 GR1 (§2014:7.3.6.2, §2002:7.2.6.2): "The order of
      *> precedence and the rules for evaluation of compile-time boolean
      *> expressions are shown in 8.8.2, Boolean expressions." There,
      *> "Expressions within parentheses shall be evaluated before the
      *> parenthesized expression is used in the evaluation of a more
      *> inclusive expression", so the conjunction of B"1" and B"0" is
      *> B"0".
      *> Fails if the parentheses are skipped: B-AND goes before B-OR,
      *> the value is B"1", and AND FIRST is displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTPAREN.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF (B"1" B-OR B"1") B-AND B"0" = B"0"
           DISPLAY "PARENTHESES FIRST"
       >>ELSE
           DISPLAY "AND FIRST"
       >>END-IF
           STOP RUN.
