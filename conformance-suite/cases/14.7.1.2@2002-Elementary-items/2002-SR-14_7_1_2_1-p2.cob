      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_1-p2
      *> rules: [2002-SR-14.7.1.2.1-p2, 2014-SR-14.8.1.2.1-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.2.1 p2 (Elementary items). A refusal: the rule
      *> forbids line 19 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1688 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 Q USAGE POINTER.
       PROCEDURE DIVISION USING Q.
       END PROGRAM SUBP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE PROGRAM-POINTER.
       01 R USAGE POINTER.
       PROCEDURE DIVISION.
           CALL SUBP USING BY REFERENCE P
           STOP RUN.
       END PROGRAM MAINP.
