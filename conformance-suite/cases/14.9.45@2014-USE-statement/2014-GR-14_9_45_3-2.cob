      *>--- conformance-case
      *> id: 2014-GR-14_9_45_3-2
      *> rules: [2014-GR-14.9.45.3-2]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.45.3 GR2 (USE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2014:14.9.45.3 GR2 (ALL FORMATS), a Format 4 declarative: the
      *> RAISE in D1 would execute D1 again, so EC-FLOW-USE is set.
       >>TURN EC-FLOW-USE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E USAGE OBJECT REFERENCE G2C.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EO G2C.
       D1-P.
           DISPLAY "D1 IN"
           RAISE E
           DISPLAY "D1 OUT".
       DF SECTION.
           USE AFTER EC EC-FLOW-USE.
       DF-P.
           DISPLAY "FLOW " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MM SECTION.
       M1.
           INVOKE G2C "NEW" RETURNING E
           RAISE E
           DISPLAY "AFTER"
           STOP RUN.
       END PROGRAM G2EO.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS G2C.
