      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-11-2
      *> rules: [2002-SR-12.2.6.2-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR11 (SPECIAL-NAMES paragraph). A refusal: the
      *> rule forbids line 6 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1906 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A1 IS SYMC "B"
           SYMBOLIC CHARACTERS SYMC IS 66.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY X
           STOP RUN.
