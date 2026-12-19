      *>--- conformance-case
      *> id: 2002-GR-8_6_3-p9
      *> rules: [2002-GR-8.6.3-p9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.6.3 p9 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: p9
      *> only points to 9.3.1, 9.3.9 and 9.3.14 for the static object
      *> data of p8. The test shows WS static vs LS automatic (p4, p6),
      *> which uses no objects; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CNTR INHERITS BASE.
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
           MOVE N TO R
           GOBACK.
       END METHOD BUMP.
       END OBJECT.
       END CLASS CNTR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CNTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OA USAGE OBJECT REFERENCE CNTR.
       01 OB USAGE OBJECT REFERENCE CNTR.
       01 V PIC 9 VALUE 0.
       01 E PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE CNTR "NEW" RETURNING OA
           INVOKE CNTR "NEW" RETURNING OB
           INVOKE OA "BUMP" RETURNING V
           INVOKE OA "BUMP" RETURNING V
           MOVE V TO E
           DISPLAY "A=" E
           INVOKE OB "BUMP" RETURNING V
           MOVE V TO E
           DISPLAY "B=" E
           STOP RUN.
       END PROGRAM MAINP.
