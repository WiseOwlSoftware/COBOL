      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-14-2
      *> rules: [2014-SR-12.3.7.2-14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.7.2 SR14 (REPOSITORY paragraph). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL5962 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PMAIN4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PLATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER PIC X.
       PROCEDURE DIVISION.
           CALL "PLATE"
           STOP RUN.
       END PROGRAM PMAIN4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLATE.
       PROCEDURE DIVISION.
           DISPLAY "LATE"
           GOBACK.
       END PROGRAM PLATE.
