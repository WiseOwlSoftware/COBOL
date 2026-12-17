      *>--- conformance-case
      *> id: 2002-SR-13_16_58_2-13
      *> rules: [2002-SR-13.16.58.2-13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR13 (USAGE clause). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1724 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
           05 F1 PIC X.
           05 P1 USAGE POINTER.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
