      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_59
      *> rules: [2014-GR-14.6.12.1.5-T14.59, GR-14.6.13.1.6-T13.84,
      *>    2002-GR-14.5.12.1.5-T14.48]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 59 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
           DISPLAY "EC-OO-METHOD RAISED".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           INVOKE EMPTYCLS "NEW" RETURNING OBJ
           INVOKE OBJ MNAME
           DISPLAY "NOT RAISED"
           STOP RUN.
       END PROGRAM ECMAIN.
