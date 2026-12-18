      *>--- conformance-case
      *> id: 2002-GR-16_1-p1
      *> rules: [2002-GR-16.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:16.1 p1 (Standard classes). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BASETEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE BASE "New" RETURNING OBJ
           IF OBJ = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "CREATED"
           END-IF
           STOP RUN.
       END PROGRAM BASETEST.
