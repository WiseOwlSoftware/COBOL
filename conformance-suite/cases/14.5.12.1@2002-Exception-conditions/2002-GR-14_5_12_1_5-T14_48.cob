      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_48
      *> rules: [2002-GR-14.5.12.1.5-T14.48, 2014-GR-14.6.12.1.5-T14.59]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 48 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. EMPTYCLS INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       END OBJECT.
       END CLASS EMPTYCLS.
       >>TURN EC-OO-METHOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EMPTYCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE.
       01 MNAME PIC X(8) VALUE "NOPE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
       ERR-P.
           DISPLAY "EC-OO-METHOD RAISED"
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           INVOKE EMPTYCLS "NEW" RETURNING OBJ
           INVOKE OBJ MNAME
           DISPLAY "NOT RAISED"
           STOP RUN.
       END PROGRAM ECMAIN.
