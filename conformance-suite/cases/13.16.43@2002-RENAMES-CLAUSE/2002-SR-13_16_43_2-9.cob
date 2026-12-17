      *>--- conformance-case
      *> id: 2002-SR-13_16_43_2-9
      *> rules: [2002-SR-13.16.43.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR9 (RENAMES clause). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2562 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENBIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 B1 PIC 1(3) USAGE BIT.
           05 B2 PIC 1(2) USAGE BIT.
           05 B3 PIC 1(3) USAGE BIT.
       66 R RENAMES B1 THROUGH B2.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
