      *>--- conformance-case
      *> id: 2002-FMT-14_8_25_1
      *> rules: [2002-FMT-14.8.25.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.25.1 (MULTIPLY statement). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1689 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 2.
       01 B PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
           MULTIPLY A BY 3.
           DISPLAY B.
           STOP RUN.
