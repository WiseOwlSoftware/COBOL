      *>--- conformance-case
      *> id: 2002-SR-13_16_58_2-17
      *> rules: [2002-SR-13.16.58.2-17]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR17 (USAGE clause). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0881 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T TYPEDEF STRONG.
          05 REC-F PIC X.
       01 PTR-T USAGE POINTER TO REC-T.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
