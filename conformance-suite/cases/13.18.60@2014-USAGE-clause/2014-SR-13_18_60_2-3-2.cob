      *>--- conformance-case
      *> id: 2014-SR-13_18_60_2-3-2
      *> rules: [2014-SR-13.18.60.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.60.2 SR3 (USAGE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0881 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR3PAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9.99 USAGE PACKED-DECIMAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
