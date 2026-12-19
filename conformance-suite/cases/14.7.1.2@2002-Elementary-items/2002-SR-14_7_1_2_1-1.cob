      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_1-1
      *> rules: [2002-SR-14.7.1.2.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.2.1 SR1 (Elementary items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: A
      *> Format 1 CALL shall pass no object reference BY REFERENCE
      *> (14.8.4.2 SR11). The prototype CALL is admitted under 14.7.1,
      *> which requires a universal argument for a universal parameter;
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNIVSUB IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 OBJ-PARM USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING BY REFERENCE OBJ-PARM.
       END PROGRAM UNIVSUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNIVREF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM UNIVSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ-ARG USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET OBJ-ARG TO NULL
           CALL "UNIVSUB" AS UNIVSUB USING BY REFERENCE OBJ-ARG
           IF OBJ-ARG = NULL
               DISPLAY "DONE"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           STOP RUN.
       END PROGRAM UNIVREF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNIVSUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 OBJ-PARM USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING BY REFERENCE OBJ-PARM.
           IF OBJ-PARM = NULL
               DISPLAY "NULL-REF-RECEIVED"
           ELSE
               DISPLAY "WRONG-REF"
           END-IF
           EXIT PROGRAM.
       END PROGRAM UNIVSUB.
