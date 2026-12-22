      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-6-3
      *> rules: [2014-SR-13.18.40.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.2 SR6 (PICTURE clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2146 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF3517.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N CONSTANT AS 333.
       01  A PIC
       X(N)XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
