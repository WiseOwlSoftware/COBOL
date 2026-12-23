      *>--- conformance-case
      *> id: 2002-GR-8_6_3-p8-2
      *> rules: [2002-GR-8.6.3-p8, 2014-GR-8.6.3-p8]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.6.3 p8 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CTR INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           ADD 1 TO N
           MOVE N TO R.
       END METHOD BUMP.
       END FACTORY.
       END CLASS CTR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9.
       PROCEDURE DIVISION.
           INVOKE CTR "BUMP" RETURNING V
           INVOKE CTR "BUMP" RETURNING V
           DISPLAY V
           INVOKE CTR "BUMP" RETURNING V
           DISPLAY V
           STOP RUN.
       END PROGRAM MAINP.
