      *>--- conformance-case
      *> id: 2002-SR-13_16_42_2-15
      *> rules: [2002-SR-13.16.42.2-15]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR15 (REDEFINES clause). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2739 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEF15.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 B1 PIC 1 USAGE BIT.
           05 B2 PIC 1(15) USAGE BIT.
           05 B3 REDEFINES B2 PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
