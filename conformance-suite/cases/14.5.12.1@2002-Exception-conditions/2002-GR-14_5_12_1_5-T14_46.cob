      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_46
      *> rules: [2002-GR-14.5.12.1.5-T14.46, 2014-GR-14.6.12.1.5-T14.57,
      *>    2014-FMT-14.9.13.1, 2002-FMT-14.8.13.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 46 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: 14.5.12.1.4 p2: an object raised by RAISE runs 'the
      *> associated declarative' (one for its class); EC-OO-EXCEPTION
      *> arises per GRL2.1/GRL2.4 from EXIT/GOBACK RAISING; by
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
           DISPLAY "EC-OO-EXCEPTION"
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE INVOKE"
           INVOKE THROWER "THROW"
           DISPLAY "NOT RAISED"
           STOP RUN.
       END PROGRAM OOEXC.
