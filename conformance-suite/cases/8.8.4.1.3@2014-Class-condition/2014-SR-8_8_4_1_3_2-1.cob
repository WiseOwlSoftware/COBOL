      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_3_2-1
      *> rules: [2014-SR-8.8.4.1.3.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.3.2 SR1 (Class condition). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2200 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE POINTER.
       PROCEDURE DIVISION.
           IF G IS NUMERIC DISPLAY "Y" ELSE DISPLAY "N" END-IF
           STOP RUN.
