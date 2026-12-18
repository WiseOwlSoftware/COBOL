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
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
           CALL UNIVSUB USING BY REFERENCE OBJ-ARG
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
