      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1-1
      *> rules: [2002-SR-8.3.1.1-1, 2014-SR-8.3.1.1-1,
      *>    2014-SR-8.3.1.1-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1 SR1 (Character-strings). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0901 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MOVE PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "DONE".
           STOP RUN.
