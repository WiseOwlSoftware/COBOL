      *>--- conformance-case
      *> id: cce-ordering-of-national-literals
      *> rules: [SR-7.3.8.2-1, 2002-SR-7.2.7.1-1, 2014-SR-7.3.7.1-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: cce_national_literals
      *> source-format: fixed
      *>---
      *> §2023:7.3.8.2 SR1 a) 2: "If literals are specified and they
      *> are not numeric literals, the relational operator shall be"
      *> one of equality or inequality. The literals of the marked line
      *> are national. The rule is the same in 2014 and 2002.
      *> Fails if the marked line is accepted in silence, as by a
      *> compiler that looks at the operator between alphanumeric
      *> literals alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCENAT.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF N"A" = N"A"
           DISPLAY "SAME"
       >>END-IF
<<     >>IF N"A" < N"B"
           DISPLAY "OTHER"
       >>END-IF
           STOP RUN.
