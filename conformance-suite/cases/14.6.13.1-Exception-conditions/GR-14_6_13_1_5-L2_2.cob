      *>--- conformance-case
      *> id: GR-14_6_13_1_5-L2_2
      *> rules: [GR-14.6.13.1.5-L2.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.5 GRL2.2 (Exception conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCCLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXCCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEOBJ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXC-OBJ USAGE OBJECT REFERENCE EXCCLS.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-HANDLER SECTION.
           USE AFTER EXCEPTION OBJECT EXCCLS.
       EXC-PARA.
           DISPLAY "HANDLED".
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           INVOKE EXCCLS "NEW" RETURNING EXC-OBJ
           DISPLAY "BEFORE"
           RAISE EXC-OBJ
           DISPLAY "AFTER"
           STOP RUN.
       END PROGRAM USEOBJ.
