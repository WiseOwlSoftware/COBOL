      *>--- conformance-case
      *> id: cce-alphanumeric-literal-and-national-literal
      *> rules: [SR-7.3.8.2-1, 2002-SR-7.2.7.1-1, 2014-SR-7.3.7.1-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: cce_national_literals
      *> source-format: fixed
      *>---
      *> §2023:7.3.8.2 SR1 a) 1: "The operands shall be of the same
      *> category." The operands of the marked line are of the
      *> categories alphanumeric and national. The rule is the same in
      *> 2014 and 2002.
      *> Fails if the marked line is accepted in silence, as by a
      *> compiler that tells only numeric operands from the others, or
      *> compares the two as a relation condition of the procedure
      *> division does.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCENAT.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>IF "A" = N"A"
           DISPLAY "SAME"
       >>END-IF
       >>IF N"A" NOT = N"B"
           DISPLAY "OTHER"
       >>END-IF
           STOP RUN.
