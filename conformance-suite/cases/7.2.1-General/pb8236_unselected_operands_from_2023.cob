      *>--- conformance-case
      *> id: pb8236_unselected_operands_from_2023
      *> rules: [SR-7.2.1-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> At 2023 XOR is a logical operator (§2023:8.7.6), B-SHIFT-L a
      *> boolean operator (§2023:8.7.2) and a boolean expression an
      *> operand of DEFINE (§2023:7.3.11.2), so the operands refused
      *> below 2023 are accepted in the false path of an IF
      *> directive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8236M.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>IF 1 = 1 XOR 1 = 2
       >>END-IF
       >>EVALUATE B"01" B-SHIFT-L 1
       >>WHEN B"01" B-SHIFT-L 1
       >>END-EVALUATE
       >>DEFINE VV AS B"01" B-AND B"11"
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
