      *>--- conformance-case
      *> id: 2014-SR-7_3_5_1-1
      *> rules: [2014-SR-7.3.5.1-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.5.1 SR1 (Compile-time arithmetic expressions). A
      *> refusal: the rule forbids line 10 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL1547 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 r42 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
      *> §2014:7.3.5.1 SR1 b). A refusal: an operand of a compile-time
      *> arithmetic expression is a constant-name whose value is an
      *> alphanumeric literal, not a fixed-point numeric literal.
      *> Conforming control: g2cta01_formation_in_range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7351A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S CONSTANT AS "A".
       01 K CONSTANT AS S + 1.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
