      *>--- conformance-case
      *> id: 2014-SR-14_9_12_2-3
      *> rules: [2014-SR-14.9.12.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.12.2 SR3 (EVALUATE statement). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1999 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S51F1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NREV FOR NATIONAL IS N"CBA"
           ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE X
             WHEN "A" THRU "C" IN NREV DISPLAY "IN"
             WHEN OTHER DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
