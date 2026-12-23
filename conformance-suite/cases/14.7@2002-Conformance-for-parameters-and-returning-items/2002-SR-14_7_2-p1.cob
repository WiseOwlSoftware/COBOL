      *>--- conformance-case
      *> id: 2002-SR-14_7_2-p1
      *> rules: [2002-SR-14.7.2-p1, 2014-SR-14.8.2-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2 p1 (Conformance for parameters and returning
      *> items). A refusal: the rule forbids line 18 of the program
      *> below, and WiseOwl refuses it at 2002 with COBOL1736 there; a
      *> compiler that accepts it fails. Placed from the confirmation
      *> pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-R PIC 9(3).
       PROCEDURE DIVISION RETURNING LS-R.
       END PROGRAM SUBP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(3).
       PROCEDURE DIVISION.
           CALL SUBP
           DISPLAY WS-R
           STOP RUN.
       END PROGRAM MAINP.
