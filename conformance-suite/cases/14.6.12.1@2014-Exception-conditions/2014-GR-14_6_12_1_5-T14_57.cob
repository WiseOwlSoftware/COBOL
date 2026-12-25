      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_57
      *> rules: [2014-GR-14.6.12.1.5-T14.57,
      *>    2002-GR-14.5.12.1.5-T14.46]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 57 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. ERRCLS INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS ERRCLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. THROWER INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS ERRCLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. THROW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 ERR USAGE OBJECT REFERENCE ERRCLS.
       PROCEDURE DIVISION RAISING ERRCLS.
           INVOKE ERRCLS "NEW" RETURNING ERR
           EXIT METHOD RAISING ERR.
       END METHOD THROW.
       END FACTORY.
       END CLASS THROWER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OOEXC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS THROWER.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EC-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
       EC-PARA.
           DISPLAY "EC-OO-EXCEPTION".
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE INVOKE"
           INVOKE THROWER "THROW"
           DISPLAY "NOT RAISED"
           STOP RUN.
       END PROGRAM OOEXC.
