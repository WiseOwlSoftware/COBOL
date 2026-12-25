      *>--- conformance-case
      *> id: l1c05-cce-arith-nonnumeric-operand
      *> rules: [SR-7.3.8.2-2, 2014-SR-7.3.7.1-2, 2002-SR-7.2.7.1-2,
      *>    2014-SR-7.3.5.1-1, SR-7.3.6.2-1, 2002-SR-7.2.5.1-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: cce_relations_well_formed
      *> source-format: fixed
      *>---
      *> §2023:7.3.8.2 SR2: "An arithmetic expression in a constant
      *> conditional expression shall be formed in accordance with
      *> 7.3.6, Compile-time arithmetic expressions." §2023:7.3.6.2 SR1
      *> b) allows fixed-point numeric literals alone as operands.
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
       >>IF "A" NOT = "B"
           DISPLAY "OTHER"
       >>END-IF
       >>IF 2 * 2 = 4
           DISPLAY "FOUR"
       >>END-IF
       >>IF 6 / 2 = 3
           DISPLAY "THREE"
       >>END-IF
<<     >>IF 1 + "1" = 2
           DISPLAY "TWO"
       >>END-IF
           STOP RUN.
