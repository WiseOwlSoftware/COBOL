      *>--- conformance-case
      *> id: 2002-SR-13_16_42_2-9
      *> rules: [2002-SR-13.16.42.2-9, 2014-SR-13.18.44.2-8]
      *> source-format: fixed
      *> portable: unverified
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
           05  B REDEFINES A PIC X(8).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
