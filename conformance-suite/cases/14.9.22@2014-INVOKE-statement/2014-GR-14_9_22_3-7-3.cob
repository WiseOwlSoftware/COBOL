      *>--- conformance-case
      *> id: 2014-GR-14_9_22_3-7-3
      *> rules: [2014-GR-14.9.22.3-7]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.22.3 GR7 (INVOKE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-OO-UNIVERSAL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNIVACT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CUVN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 C USAGE OBJECT REFERENCE CUVN.
       01 W PIC 9(6) VALUE 7.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-UNIVERSAL.
       H-P.
           DISPLAY "HANDLED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE CUVN "NEW" RETURNING C.
           SET O TO C.
           DISPLAY "BEFORE".
           INVOKE O "TAKE" RETURNING W.
           DISPLAY "AFTER".
           STOP RUN.
       END PROGRAM UNIVACT.
       >>TURN EC-OO-UNIVERSAL CHECKING OFF
       IDENTIFICATION DIVISION.
       CLASS-ID. CUVN INHERITS FROM BASE.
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
           DISPLAY "TAKE RAN".
       END METHOD TAKE.
       END OBJECT.
       END CLASS CUVN.
