      *>--- conformance-case
      *> id: 2014-SR-12_3_6_2-28
      *> rules: [2014-SR-12.3.6.2-28, 2002-SR-12.2.6.2-24,
      *>    SR-12.3.7.3-28]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-12_3_6_2-28-control
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR28 (SPECIAL-NAMES paragraph). A refusal: the
      *> rule forbids line 9 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2883 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 repair-r1
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS N"EUR" PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 E PIC U9.99.
       PROCEDURE DIVISION.
           MOVE 1.5 TO E
           DISPLAY E
           STOP RUN.
