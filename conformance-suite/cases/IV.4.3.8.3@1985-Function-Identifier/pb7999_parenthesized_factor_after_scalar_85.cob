      *>--- conformance-case
      *> id: pb7999_parenthesized_factor_after_scalar_85
      *> rules: [1985-SR-IV.4.3.8.3.3-1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:IV.4.3.8.3.3 SR1: "Argument-1 must be an
      *> identifier, a literal, or an arithmetic expression", and
      *> §1985:IV.4.3.8.2.3 SR1 lets a subscript follow only an
      *> item with an OCCURS clause or subordinate to one. A is
      *> none, so its "(" begins argument 2: SUM of 4 and
      *> (3 - 1) * 2 is 8; MIN of 4 and (- 3) is -3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7999F85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 4.
       01 B PIC S9 VALUE 3.
       01 X PIC -9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE X = FUNCTION SUM (A (B - 1) * 2)
           DISPLAY X
           COMPUTE X = FUNCTION MIN (A (- B))
           DISPLAY X
           STOP RUN.
