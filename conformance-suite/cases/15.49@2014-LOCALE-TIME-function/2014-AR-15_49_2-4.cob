      *>--- conformance-case
      *> id: 2014-AR-15_49_2-4
      *> rules: [2014-AR-15.49.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.49.2 AR4 (LOCALE-TIME function). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1664 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r24 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D072LN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE GER IS "de-DE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(20).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION LOCALE-TIME("130509" NOPE)
               TO S
           DISPLAY "[" FUNCTION TRIM(S) "]"
           STOP RUN.
