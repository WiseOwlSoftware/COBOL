      *>--- conformance-case
      *> id: 2014-SR-8_3_1_1-p1
      *> rules: [2014-SR-8.3.1.1-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.3.1.1 p1 (Character-strings). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1567 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r43 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYSN32.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ABCDEFGHIJ-ABCDEFGHIJ-ABCDEFGHIJ.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
