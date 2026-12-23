      *>--- conformance-case
      *> id: 2014-SR-6_4_1-p2-2
      *> rules: [2014-SR-6.4.1-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:6.4.1 p2 (Free-form reference format). A refusal: the
      *> rule forbids line 7 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2690 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r26 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> portable: unverified
       >>SOURCE FORMAT IS FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. D02E.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(2) VALUE ""-
    "AB".
PROCEDURE DIVISION.
    DISPLAY X
STOP RUN.
