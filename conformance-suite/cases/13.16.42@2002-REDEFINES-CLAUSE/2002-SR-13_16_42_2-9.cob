      *>--- conformance-case
      *> id: 2002-SR-13_16_42_2-9
      *> rules: [SR-13.18.44.3-8, 2014-SR-13.18.44.2-8,
      *>    2002-SR-13.16.42.2-9, 1985-SR-VI.5.10.3-6]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: redefines_not_larger_below_level_1
      *> source-format: fixed
      *>---
      *> §2002:13.16.42.2 SR9 (REDEFINES clause). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1539 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  A PIC X(4).
<<         05  B REDEFINES A PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
