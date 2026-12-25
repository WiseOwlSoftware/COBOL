      *>--- conformance-case
      *> id: cce_national_literals
      *> rules: [SR-7.3.8.2-1, 2002-SR-7.2.7.1-1, 2014-SR-7.3.7.1-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.8.2 SR1 a): two national literals in a relation with
      *> the operators of equality. The rule is the same in 2014 and
      *> 2002. The control of
      *> cce-alphanumeric-literal-and-national-literal and of
      *> cce-ordering-of-national-literals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCENAT.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF N"A" = N"A"
           DISPLAY "SAME"
       >>END-IF
       >>IF N"A" NOT = N"B"
           DISPLAY "OTHER"
       >>END-IF
           STOP RUN.
