      *>--- conformance-case
      *> id: pb8237_unselected_operands_well_formed
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The control of the pb8237 refusals: an operand of a
      *> directive that no rule of its written form refuses is
      *> accepted in the false path of an IF directive (§2023:7.2.1;
      *> §2014:7.2; §2002:7.1). ZZ and YY are defined nowhere, so
      *> what they stand for is not known there, and a rule about
      *> their value or category refuses nothing. The DISPLAY
      *> statement is all the program does.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8237R.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>IF ZZ = "A"
       >>END-IF
       >>IF ZZ > 1
       >>END-IF
       >>IF ZZ
       >>END-IF
       >>IF ZZ B-AND B"1"
       >>END-IF
       >>IF (ZZ) = B"1"
       >>END-IF
       >>IF ZZ / YY + 2 * 2 = 5
       >>END-IF
       >>IF 1 / (ZZ - 1) = 1
       >>END-IF
       >>EVALUATE ZZ
       >>WHEN 1
       >>WHEN 2 THRU YY
       >>END-EVALUATE
       >>EVALUATE ZZ
       >>WHEN "A"
       >>WHEN YY
       >>END-EVALUATE
       >>DEFINE V1 AS ZZ
       >>DEFINE V2 AS ZZ / 4
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
