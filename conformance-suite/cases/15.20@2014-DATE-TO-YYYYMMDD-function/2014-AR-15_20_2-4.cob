      *>--- conformance-case
      *> id: 2014-AR-15_20_2-4
      *> rules: [2014-AR-15.20.2-4]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.20.2 AR4 (DATE-TO-YYYYMMDD function). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r22 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTYARG3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(8).
       01 E PIC Z(7)9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  CAUGHT".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "A3-1601"
           COMPUTE R =
               FUNCTION DATE-TO-YYYYMMDD(101 200 1601)
           MOVE R TO E
           DISPLAY "  " E
           DISPLAY "A3-1600"
           COMPUTE R =
               FUNCTION DATE-TO-YYYYMMDD(101 200 1600)
           DISPLAY "A3-9999"
           COMPUTE R =
               FUNCTION DATE-TO-YYYYMMDD(101 -1000 9999)
           MOVE R TO E
           DISPLAY "  " E
           DISPLAY "A3-10000"
           COMPUTE R =
               FUNCTION DATE-TO-YYYYMMDD(101 -1000 10000)
           STOP RUN.
