      *>--- conformance-case
      *> id: 2002-GR-9_3_9-p2-legal
      *> rules: [2002-GR-9.3.9-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.9 p2 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: Each factory
      *> object has its own copy of inherited data, distinct from the
      *> copy belonging to a factory object of an inherited class;
      *> initialized when the factory of the subclass is created; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CLS-A INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. INCR.
       PROCEDURE DIVISION.
           ADD 1 TO CNT.
       END METHOD INCR.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETCNT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
           MOVE CNT TO R.
       END METHOD GETCNT.
       END FACTORY.
       END CLASS CLS-A.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLS-B INHERITS CLS-A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLS-A.
       END CLASS CLS-B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLS-A
           CLASS CLS-B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC X VALUE SPACE.
       PROCEDURE DIVISION.
           INVOKE CLS-A "INCR"
           INVOKE CLS-B "INCR"
           INVOKE CLS-B "INCR"
           INVOKE CLS-A "GETCNT" RETURNING WS-R
           DISPLAY "A=" WS-R
           INVOKE CLS-B "GETCNT" RETURNING WS-R
           DISPLAY "B=" WS-R
           STOP RUN.
       END PROGRAM MAINPROG.
