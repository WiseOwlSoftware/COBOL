      *>--- conformance-case
      *> id: 2002-GR-8_6_3-p8
      *> rules: [2002-GR-8.6.3-p8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.6.3 p8 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CTR INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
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
       END OBJECT.
       END CLASS CTR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE CTR.
       01 B USAGE OBJECT REFERENCE CTR.
       01 V PIC 9.
       01  V-E PIC X.
       PROCEDURE DIVISION.
           INVOKE CTR "New" RETURNING A
           INVOKE CTR "New" RETURNING B
           INVOKE A "BUMP" RETURNING V
           INVOKE A "BUMP" RETURNING V
           MOVE V TO V-E
           DISPLAY V-E
           INVOKE B "BUMP" RETURNING V
           MOVE V TO V-E
           DISPLAY V-E
           STOP RUN.
       END PROGRAM MAINP.
