      *>--- conformance-case
      *> id: 2002-SR-13_16_56_2-1
      *> rules: [2002-SR-13.16.56.2-1, 2014-SR-13.18.58.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.56.2 SR1 (TYPEDEF clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1529 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDSTRONG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-NUM TYPEDEF STRONG PIC 9(4).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
