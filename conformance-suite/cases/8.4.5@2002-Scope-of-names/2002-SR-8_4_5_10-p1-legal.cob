      *>--- conformance-case
      *> id: 2002-SR-8_4_5_10-p1-legal
      *> rules: [2002-SR-8.4.5.10-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5.10 p1 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Property CNT is declared in PMAIN's REPOSITORY (PROPERTY CNT),
      *> so CNT OF OBJ is legal; but the test DISPLAYs CNT OF OBJ, an
      *> unedited numeric PIC 9(3) item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CTR INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 0 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS CTR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CTR
           PROPERTY CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CTR.
       01 WS-OUT PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
           INVOKE CTR "NEW" RETURNING OBJ
           MOVE 42 TO CNT OF OBJ
           MOVE CNT OF OBJ TO WS-OUT
           DISPLAY WS-OUT
           MOVE 7 TO CNT OF OBJ
           MOVE CNT OF OBJ TO WS-OUT
           DISPLAY WS-OUT
           STOP RUN.
       END PROGRAM PMAIN.
