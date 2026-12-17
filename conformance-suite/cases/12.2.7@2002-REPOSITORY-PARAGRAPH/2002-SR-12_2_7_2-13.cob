      *>--- conformance-case
      *> id: 2002-SR-12_2_7_2-13
      *> rules: [2002-SR-12.2.7.2-13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.7.2 SR13 (REPOSITORY paragraph). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1649 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MAX PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
