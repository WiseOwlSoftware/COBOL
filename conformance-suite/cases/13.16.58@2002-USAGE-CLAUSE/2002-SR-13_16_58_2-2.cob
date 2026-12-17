      *>--- conformance-case
      *> id: 2002-SR-13_16_58_2-2
      *> rules: [2002-SR-13.16.58.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR2 (USAGE clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1927 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USG01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP USAGE BINARY.
           05  A PIC 9(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
           MOVE 12 TO A
           DISPLAY A
           STOP RUN.
