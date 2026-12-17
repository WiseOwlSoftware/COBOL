      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1-4
      *> rules: [2002-SR-8.4.1.1-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.1.1 SR4 (Uniqueness of reference). A refusal: the
      *> rule forbids line 9 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1639 there; a compiler that accepts it
      *> fails. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MY-TYPE TYPEDEF.
          05 FLD PIC 9.
       01 WS-ITEM PIC 9 VALUE 7.
       PROCEDURE DIVISION.
           DISPLAY FLD.
           STOP RUN.
