      *>--- conformance-case
      *> id: 2002-GR-14_5_2_2-p1
      *> rules: [2002-GR-14.5.2.2-p1, 2014-GR-14.6.2.2-p1,
      *>    2002-GR-8.6.3-p6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.2.2 p1 (State of a function, method, object, or
      *> program). An output test: the program must translate and run at
      *> 2002 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
       01 CNT PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY CNT-E.
       END METHOD BUMP.
       END OBJECT.
       END CLASS COUNTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS COUNTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ1 USAGE OBJECT REFERENCE COUNTER.
       01 OBJ2 USAGE OBJECT REFERENCE COUNTER.
       PROCEDURE DIVISION.
           INVOKE COUNTER "NEW" RETURNING OBJ1
           INVOKE OBJ1 "BUMP"
           INVOKE OBJ1 "BUMP"
           INVOKE COUNTER "NEW" RETURNING OBJ2
           INVOKE OBJ2 "BUMP"
           STOP RUN.
       END PROGRAM MAINPROG.
