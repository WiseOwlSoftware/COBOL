      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_2-L2_2
      *> rules: [2002-SR-14.7.1.2.2-L2.2, 2014-SR-14.8.1.2.2-L2.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.2.2 SRL2.2 (Elementary items). A refusal: the rule
      *> forbids line 21 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2470 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ADDONE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(3).
       01 R PIC 9(3).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = N + 1
           GOBACK.
       END FUNCTION ADDONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ADDONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION ADDONE("12") TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM MAINP.
