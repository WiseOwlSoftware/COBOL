      *>--- conformance-case
      *> id: 2014-SR-12_3_6_2-17
      *> rules: [2014-SR-12.3.6.2-17]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.6.2 SR17 (SPECIAL-NAMES paragraph). A refusal: the
      *> rule forbids line 7 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1671 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 repair-r1
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET S1 IS STANDARD-1
           CLASS K IS X"00" THRU "z" "{|}~" X"7F" "é" IN S1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
           STOP RUN.
