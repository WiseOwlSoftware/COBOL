      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_4-L2_2
      *> rules: [2002-GR-14.5.12.1.4-L2.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.4 GRL2.2 (Exception conditions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. MYEXC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS MYEXC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYEXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXC-OBJ USAGE OBJECT REFERENCE MYEXC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-HANDLER SECTION.
           USE AFTER EXCEPTION OBJECT MYEXC.
       EXC-PARA.
           DISPLAY "HANDLED".
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           INVOKE MYEXC "NEW" RETURNING EXC-OBJ
           DISPLAY "BEFORE"
           RAISE EXC-OBJ
           DISPLAY "AFTER"
           STOP RUN.
       END PROGRAM MAINP.
