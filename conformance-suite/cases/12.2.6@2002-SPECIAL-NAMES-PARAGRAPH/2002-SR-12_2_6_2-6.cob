      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-6
      *> rules: [2002-SR-12.2.6.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR6 (SPECIAL-NAMES paragraph). A refusal: the
      *> rule forbids line 8 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL0817 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR6TEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS TOP-PAGE.
       PROCEDURE DIVISION.
           DISPLAY "X" UPON TOP-PAGE.
           STOP RUN.
