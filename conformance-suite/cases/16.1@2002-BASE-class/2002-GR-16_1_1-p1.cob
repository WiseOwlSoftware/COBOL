      *>--- conformance-case
      *> id: 2002-GR-16_1_1-p1
      *> rules: [2002-GR-16.1.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:16.1.1 p1 (BASE class). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CTR INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS CTR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CTR.
       PROCEDURE DIVISION.
           INVOKE CTR "New" RETURNING OBJ
           IF OBJ = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "CREATED"
           END-IF
           STOP RUN.
       END PROGRAM MAINP.
