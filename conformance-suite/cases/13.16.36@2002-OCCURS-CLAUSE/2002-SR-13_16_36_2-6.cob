      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-6
      *> rules: [2002-SR-13.16.36.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR6 (OCCURS clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2787 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCKEY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 TIMES ASCENDING KEY IS K INDEXED BY I.
             10 K PIC 9 OCCURS 2 TIMES.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
