      *>--- conformance-case
      *> id: 2014-GR-12_3_7_3-7
      *> rules: [2014-GR-12.3.7.3-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.7.3 GR7 (REPOSITORY paragraph). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0813 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S021PIF USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       END INTERFACE S021PIF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021G7.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE S021PIF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE S021PIF.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
