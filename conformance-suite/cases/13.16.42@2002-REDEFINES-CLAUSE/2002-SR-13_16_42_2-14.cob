      *>--- conformance-case
      *> id: 2002-SR-13_16_42_2-14
      *> rules: [2002-SR-13.16.42.2-14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR14 (REDEFINES clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1697 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 X REDEFINES P PIC X(8).
       PROCEDURE DIVISION.
           DISPLAY "DONE".
           STOP RUN.
