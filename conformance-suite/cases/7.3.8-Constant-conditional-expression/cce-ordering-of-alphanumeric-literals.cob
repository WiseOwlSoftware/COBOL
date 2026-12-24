      *>--- conformance-case
      *> id: cce-ordering-of-alphanumeric-literals
      *> rules: [SR-7.3.8.2-1, 2002-SR-7.2.7.1-1, 2014-SR-7.3.7.1-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: cce_relations_well_formed
      *> source-format: fixed
      *>---
      *> §2023:7.3.8.2 SR1 a) 2: "If literals are specified and they are
      *> not numeric literals, the relational operator shall be" one of
      *> equality or inequality. The rule is the same in 2014 and 2002.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCEOK.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF 3 > 1 AND 3 < 5
           DISPLAY "ORDER"
       >>END-IF
       >>IF "1" = "1"
           DISPLAY "SAME"
       >>END-IF
<<     >>IF "A" < "B"
           DISPLAY "OTHER"
       >>END-IF
       >>IF 2 * 2 = 4
           DISPLAY "FOUR"
       >>END-IF
       >>IF 6 / 2 = 3
           DISPLAY "THREE"
       >>END-IF
       >>IF 1 + 1 = 2
           DISPLAY "TWO"
       >>END-IF
           STOP RUN.
