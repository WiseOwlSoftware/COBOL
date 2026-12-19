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
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR1:
      *> if either the argument or the formal parameter is a universal
      *> object reference, the other shall be one. Both here are USAGE
      *> OBJECT REFERENCE with no class-name, so the form is permitted;
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNIVREF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ-ARG USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET OBJ-ARG TO NULL
           CALL "UNIVSUB" USING BY REFERENCE OBJ-ARG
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
