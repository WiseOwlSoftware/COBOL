      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_46
      *> rules: [2002-GR-14.5.12.1.5-T14.46]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 46 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ERRCLS INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS ERRCLS.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OOEXC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ERRCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE ERRCLS.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EC-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
       EC-PARA.
           DISPLAY FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           INVOKE ERRCLS "NEW" RETURNING OBJ
           DISPLAY "BEFORE RAISE"
           RAISE OBJ
           DISPLAY "NOT RAISED"
           STOP RUN.
       END PROGRAM OOEXC.
