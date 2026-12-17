      *>--- conformance-case
      *> id: 2002-SR-13_16_47_2-5
      *> rules: [2002-SR-13.16.47.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.47.2 SR5 (SAME AS clause). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1556 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 ITEM-A PIC X(3) OCCURS 2 TIMES.
          05 ITEM-B PIC X(3).
       01 COPY-ITEM SAME AS ITEM-A.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
