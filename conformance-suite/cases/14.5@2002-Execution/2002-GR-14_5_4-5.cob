      *>--- conformance-case
      *> id: 2002-GR-14_5_4-5
      *> rules: [2002-GR-14.5.4-5, 2014-GR-14.6.4-5, 2014-GR-14.6.5-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.4 GR5 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: Portability
      *> rule: the test DISPLAYs WS, an unedited numeric item PIC 9(3);
      *> its device form is the implementor's (14.9.11.4 GR1). It must
      *> go through a numeric-edited item; by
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
       01 WS-E PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE COUNTER "NEW" RETURNING OBJ
           MOVE CNT OF OBJ TO WS
           MOVE WS TO WS-E
           DISPLAY WS-E
           MOVE 42 TO CNT OF OBJ
           MOVE CNT OF OBJ TO WS
           MOVE WS TO WS-E
           DISPLAY WS-E
           COMPUTE WS = CNT OF OBJ + 1
           MOVE WS TO WS-E
           DISPLAY WS-E
           STOP RUN.
       END PROGRAM PROPTEST.
