      *>--- conformance-case
      *> id: 2002-AR-15_55_2-4
      *> rules: [2002-AR-15.55.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.55.2 AR4 (NUMVAL-C function). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1644 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TNUMVC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "F"
           CURRENCY SIGN IS "$".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3)V99.
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION NUMVAL-C("$1.50")
           DISPLAY N
           STOP RUN.
