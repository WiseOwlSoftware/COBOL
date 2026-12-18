      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-1
      *> rules: [2002-SR-14.7.2.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2.2 SR1 (Returning items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. MAKER INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MAKEONE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING R.
           INVOKE BASE "New" RETURNING R
           GOBACK.
       END METHOD MAKEONE.
       END FACTORY.
       END CLASS MAKER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MAKER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RES USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET RES TO NULL
           INVOKE MAKER "MAKEONE" RETURNING RES
           IF RES = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "OBJECT"
           END-IF
           STOP RUN.
       END PROGRAM MAINPROG.
