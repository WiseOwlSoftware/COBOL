      *>--- conformance-case
      *> id: 2002-GR-14_5_4-5
      *> rules: [2002-GR-14.5.4-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.4 GR5 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. COUNTER INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 7 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS COUNTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS COUNTER
           PROPERTY CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE COUNTER.
       01 WS PIC 9(3).
       PROCEDURE DIVISION.
           INVOKE COUNTER "NEW" RETURNING OBJ
           MOVE CNT OF OBJ TO WS
           DISPLAY WS
           MOVE 42 TO CNT OF OBJ
           MOVE CNT OF OBJ TO WS
           DISPLAY WS
           COMPUTE WS = CNT OF OBJ + 1
           DISPLAY WS
           STOP RUN.
       END PROGRAM PROPTEST.
