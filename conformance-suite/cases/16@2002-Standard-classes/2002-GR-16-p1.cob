      *>--- conformance-case
      *> id: 2002-GR-16-p1
      *> rules: [2002-GR-16-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:16 p1 (Standard classes). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TESTBASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET OBJ TO NULL
           INVOKE BASE "NEW" RETURNING OBJ
           IF OBJ NOT = NULL
               DISPLAY "BASE OK"
           ELSE
               DISPLAY "NULL"
           END-IF
           STOP RUN.
       END PROGRAM TESTBASE.
