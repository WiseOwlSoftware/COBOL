      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_62
      *> rules: [2014-GR-14.6.12.1.5-T14.62, GR-14.6.13.1.6-T13.87]
      *> accept: {from: 2014}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 62 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-OO-UNIVERSAL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OOUFATAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OOUC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 W PIC 9(6) VALUE 7.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-UNIVERSAL.
       H-P.
           DISPLAY "DECL " FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE OOUC "NEW" RETURNING U
           DISPLAY "BEFORE"
           INVOKE U "TAKE" RETURNING W
           DISPLAY "AFTER"
           STOP RUN.
       END PROGRAM OOUFATAL.
       IDENTIFICATION DIVISION.
       CLASS-ID. OOUC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK PIC 9(4).
       PROCEDURE DIVISION RETURNING LK.
       MAIN-P.
           DISPLAY "TAKE RAN"
           MOVE 1 TO LK.
       END METHOD TAKE.
       END OBJECT.
       END CLASS OOUC.
