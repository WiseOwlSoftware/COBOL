      *>--- conformance-case
      *> id: 2002-SR-8_4_5_10-p1-legal
      *> rules: [2002-SR-8.4.5.10-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5.10 p1 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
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
       PROCEDURE DIVISION.
           INVOKE CTR "NEW" RETURNING OBJ
           MOVE 42 TO CNT OF OBJ
           DISPLAY CNT OF OBJ
           MOVE 7 TO CNT OF OBJ
           DISPLAY CNT OF OBJ
           STOP RUN.
       END PROGRAM PMAIN.
