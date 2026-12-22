      *>--- conformance-case
      *> id: pb8102-evaluate-constant-name-literal-pair
      *> rules: [SR-14.9.13.3-10, GR-14.9.13.4-1, 2002-SR-14.8.12.2-9, 2002-GR-14.8.12.3-1,
      *>     2014-SR-14.9.12.2-10, 2014-GR-14.9.12.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> GR1 of EVALUATE (2002:14.8.12.3, 2014:14.9.12.3, 2023:14.9.13.4):
      *> "If an operand of the EVALUATE statement consists of a single
      *> literal, that operand is treated as a literal, not as an
      *> expression." The table of operand combinations leaves the cell
      *> of a literal subject and a literal object blank, and a blank is
      *> "an invalid combination" (2002 SR9, 2014 and 2023 SR10).
      *> A constant-name has the effect "as if literal-1 ... were written
      *> where constant-name-1 is written" (2002:13.9.3 GR1, 2014:13.10.3
      *> GR1, 2023:13.10.4 GR1), so KN is a literal here, not an
      *> identifier. The control is line F of
      *> pb8102_evaluate_single_literal_operands.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8102B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KN CONSTANT AS 5.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE KN
               WHEN 5 DISPLAY "Y"
               WHEN OTHER DISPLAY "N"
           END-EVALUATE
           STOP RUN.
