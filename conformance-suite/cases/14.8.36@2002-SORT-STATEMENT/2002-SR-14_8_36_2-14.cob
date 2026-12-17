      *>--- conformance-case
      *> id: 2002-SR-14_8_36_2-14
      *> rules: [2002-SR-14.8.36.2-14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.2 SR14 (SORT statement). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRT14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM OCCURS 3 TIMES.
             10 K PIC 9.
             10 SUB OCCURS 2 TIMES.
                15 S PIC 9.
       PROCEDURE DIVISION.
           SORT ELEM ON ASCENDING KEY S.
           STOP RUN.
