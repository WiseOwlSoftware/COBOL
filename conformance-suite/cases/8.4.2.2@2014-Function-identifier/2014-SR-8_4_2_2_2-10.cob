      *>--- conformance-case
      *> id: 2014-SR-8_4_2_2_2-10
      *> rules: [2014-SR-8.4.2.2.2-10]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.2.2 SR10 (Function-identifier). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNVO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-O USAGE OBJECT REFERENCE.
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING BY VALUE L-O RETURNING L-R.
           IF L-O = NULL
               MOVE "NULL" TO L-R
           ELSE
               MOVE "OBJ" TO L-R
           END-IF
           GOBACK.
       END FUNCTION FNVO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PVALO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           FUNCTION FNVO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION FNVO (O)
           INVOKE BASE "NEW" RETURNING O
           DISPLAY FUNCTION FNVO (O)
           STOP RUN.
       END PROGRAM PVALO.
