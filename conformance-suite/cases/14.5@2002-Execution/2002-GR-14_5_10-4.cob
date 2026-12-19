      *>--- conformance-case
      *> id: 2002-GR-14_5_10-4
      *> rules: [2002-GR-14.5.10-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.10 GR4 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WEAK: 14.5.10 GR4:
      *> 'All instance objects are destroyed.' This happens at run unit
      *> termination, after STOP RUN, so no later DISPLAY can show
      *> whether objects were destroyed; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "HELLO FROM OBJECT"
           EXIT METHOD.
       END METHOD GREET.
       END OBJECT.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE GREETER.
       PROCEDURE DIVISION.
           INVOKE GREETER "NEW" RETURNING OBJ
           INVOKE OBJ "GREET"
           INVOKE OBJ "GREET"
           DISPLAY "BEFORE STOP RUN"
           STOP RUN.
       END PROGRAM MAINPGM.
