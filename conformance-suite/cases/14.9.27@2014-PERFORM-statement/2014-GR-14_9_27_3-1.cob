      *>--- conformance-case
      *> id: 2014-GR-14_9_27_3-1
      *> rules: [2014-GR-14.9.27.3-1]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.27.3 GR1 (PERFORM statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-RANGE-PERFORM-VARYING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR1REINIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC 9 OCCURS 5 INDEXED BY IX.
       01 U.
          05 F PIC 9 OCCURS 5 INDEXED BY JX.
       01 S PIC S9 VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-PERFORM-VARYING.
       H-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           MOVE 1 TO S.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > 2
                   AFTER JX FROM S BY 1 UNTIL JX > 1
               DISPLAY "BODY"
               MOVE 0 TO S
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
