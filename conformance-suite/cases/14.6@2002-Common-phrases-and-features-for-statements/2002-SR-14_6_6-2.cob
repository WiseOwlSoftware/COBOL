      *>--- conformance-case
      *> id: 2002-SR-14_6_6-2
      *> rules: [2002-SR-14.6.6-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.6.6 SR2 (Common phrases and features for statements).
      *> A refusal: the rule forbids line 9 of the program below, and
      *> WiseOwl refuses it at 2002 with COBOL0805 there; a compiler
      *> that accepts it fails. Placed from the audit's draft, confirmed
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 1.
       01 C PIC 9(30) VALUE 1.
       01 B PIC V9 VALUE .5.
       PROCEDURE DIVISION.
           ADD B TO A.
           DISPLAY "DONE".
           STOP RUN.
