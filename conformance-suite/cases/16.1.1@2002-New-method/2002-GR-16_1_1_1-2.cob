      *>--- conformance-case
      *> id: 2002-GR-16_1_1_1-2
      *> rules: [2002-GR-16.1.1.1-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:16.1.1.1 GR2 (New method). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Widget INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS Widget.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Widget.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE Widget.
       PROCEDURE DIVISION.
           SET OBJ TO NULL
           INVOKE Widget "New" RETURNING OBJ
           IF OBJ = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "CREATED"
           END-IF
           STOP RUN.
       END PROGRAM MAINPROG.
