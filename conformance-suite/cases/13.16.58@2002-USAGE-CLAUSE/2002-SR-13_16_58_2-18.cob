      *>--- conformance-case
      *> id: 2002-SR-13_16_58_2-18
      *> rules: [2002-SR-13.16.58.2-18]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR18 (USAGE clause). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0881 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROTO1 IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM PROTO1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PROTO1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP-TYPE USAGE PROGRAM-POINTER TO PROTO1.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM MAINPROG.
