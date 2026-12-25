      *>--- conformance-case
      *> id: 2014-AR-15_43_2-1
      *> rules: [2014-AR-15.43.2-1, 2014-FMT-15.43.1, AR-15.47.3-1,
      *>    2002-AR-15.37.2-1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:15.43.2 AR1 (INTEGER-OF-DAY function). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r24 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 1900 is divisible by 4 and by 100, not by 400: no leap year in
      *> the Gregorian calendar, so it has no day 366.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IODRANGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(8).
       01 R PIC 9(7).
       01 E PIC Z(7)9.
       01 V PIC X(7).
       PROCEDURE DIVISION.
       DECLARATIVES.
       BAD SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       BAD-P.
           MOVE "INVALID" TO V.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE 1600366 TO A
           PERFORM ONE-P
           MOVE 1601001 TO A
           PERFORM ONE-P
           MOVE 9999365 TO A
           PERFORM ONE-P
           MOVE 10000001 TO A
           PERFORM ONE-P
           MOVE 1999365 TO A
           PERFORM ONE-P
           MOVE 1999366 TO A
           PERFORM ONE-P
           MOVE 2000366 TO A
           PERFORM ONE-P
           MOVE 2000367 TO A
           PERFORM ONE-P
           MOVE 2001000 TO A
           PERFORM ONE-P
           MOVE 1900366 TO A
           PERFORM ONE-P
           STOP RUN.
       ONE-P.
           MOVE "VALID" TO V
           COMPUTE R = FUNCTION INTEGER-OF-DAY (A)
           MOVE A TO E
           DISPLAY E " " V.
