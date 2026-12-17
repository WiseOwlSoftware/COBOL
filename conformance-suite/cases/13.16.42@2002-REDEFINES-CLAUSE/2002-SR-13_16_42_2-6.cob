      *>--- conformance-case
      *> id: 2002-SR-13_16_42_2-6
      *> rules: [2002-SR-13.16.42.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR6 (REDEFINES clause). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1701 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 A PIC X OCCURS 4 TIMES.
          05 B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
           MOVE "ABCD" TO B
           DISPLAY B
           STOP RUN.
