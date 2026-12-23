      *>--- conformance-case
      *> id: 2014-SR-12_3_6_2-27
      *> rules: [2014-SR-12.3.6.2-27]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.6.2 SR27 (SPECIAL-NAMES paragraph). A refusal: the
      *> rule forbids line 7 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL0891 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 repair-r1
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURSYM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
      *> violating line: literal-8 is one of the excluded letters
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "A".
       PROCEDURE DIVISION.
           STOP RUN.
