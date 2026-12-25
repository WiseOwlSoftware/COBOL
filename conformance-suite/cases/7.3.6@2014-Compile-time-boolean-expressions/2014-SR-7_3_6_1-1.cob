      *>--- conformance-case
      *> id: 2014-SR-7_3_6_1-1
      *> rules: [2014-SR-7.3.6.1-1, 2002-SR-7.2.6.1-1, SR-7.3.7.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: cce_boolean_operator_between_operands
      *> source-format: fixed
      *>---
      *> §2014:7.3.6.1 SR1 (§2002:7.2.6.1 SR1, §2023:7.3.7.2 SR1):
      *> "Compile-time boolean expressions shall be formed in
      *> accordance with 8.8.2, Boolean expressions", which writes a
      *> binary boolean operator between two operands. The marked line
      *> has two boolean literals and no operator between them.
      *> Fails if the marked line is accepted in silence, as when the
      *> expression ends at its first operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BF.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>IF B"1" B"1" = B"1"
           DISPLAY "ONE"
       >>END-IF
           DISPLAY "END"
           STOP RUN.
