      *>--- conformance-case
      *> id: pb8102-evaluate-boolean-literal-pair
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
      *> SR6 changes the kind only of an operand "that results in one
      *> boolean character"; B"1000" has four, so both stay literals.
      *> The control is pb8102_evaluate_single_literal_operands, line A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8102A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE B"1000"
               WHEN B"1000" DISPLAY "Y"
               WHEN OTHER DISPLAY "N"
           END-EVALUATE
           STOP RUN.
