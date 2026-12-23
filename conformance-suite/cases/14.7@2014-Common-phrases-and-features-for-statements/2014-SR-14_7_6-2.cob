      *>--- conformance-case
      *> id: 2014-SR-14_7_6-2
      *> rules: [2014-SR-14.7.6-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.7.6 SR2 (Common phrases and features for statements).
      *> A refusal: the rule forbids line 12 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL0805 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 r15 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
      *> draft 2014-SR-14.7.6-2: with a floating-point literal the other
      *> operands are still capped at 31 digits
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMPBREF.
      *> 2014-SR-14.7.6-2 b): with a floating-point literal among
      *> the operands the OTHER operands are still capped at 31.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(20) VALUE 1.
       01 B PIC V9(12) VALUE .5.
       PROCEDURE DIVISION.
           SUBTRACT 1.0E+0 A FROM B.
           STOP RUN.
