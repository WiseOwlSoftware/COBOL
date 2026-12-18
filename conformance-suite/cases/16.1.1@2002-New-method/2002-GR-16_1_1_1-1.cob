      *>--- conformance-case
      *> id: 2002-GR-16_1_1_1-1
      *> rules: [2002-GR-16.1.1.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:16.1.1.1 GR1 (New method). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. COUNTER INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. BUMP.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           DISPLAY CNT.
       END METHOD BUMP.
       END OBJECT.
       END CLASS COUNTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS COUNTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE COUNTER.
       01 O2 USAGE OBJECT REFERENCE COUNTER.
       PROCEDURE DIVISION.
           INVOKE COUNTER "NEW" RETURNING O1
           INVOKE O1 "BUMP"
           INVOKE O1 "BUMP"
           INVOKE COUNTER "NEW" RETURNING O2
           INVOKE O2 "BUMP"
           IF O1 = O2
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
       END PROGRAM MAINPG.
