      *>--- conformance-case
      *> id: 2002-GR-14_6_4-p2-2
      *> rules: [2002-GR-14.6.4-p2, 2014-GR-14.7.4-p2,
      *>    2002-GR-14.6.4-p1, 2002-FMT-14.8.45.1, 2014-FMT-14.9.45.1,
      *>    FMT-14.9.49.2, 2002-GR-14.5.12.1.2-1,
      *>    2014-GR-14.6.12.1.2-1, 2002-GR-14.5.12.1.2-2,
      *>    2014-GR-14.7.4-p1, GR-14.6.13.1.3-1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.6.4 p2 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 50.
       01 IX PIC 9 VALUE 5.
       01 T.
          05 E PIC 9 OCCURS 3 VALUE 1.
       01 A-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE EC-BOUND-SUBSCRIPT.
       SZ-1.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           ADD 60 TO A
               ON SIZE ERROR DISPLAY "SIZE ERROR 1"
               NOT ON SIZE ERROR DISPLAY "NOT SIZE ERROR 1"
           END-ADD
           MOVE A TO A-E
           DISPLAY "A=" A-E
           ADD E (IX) TO A
               ON SIZE ERROR DISPLAY "SIZE ERROR 2"
               NOT ON SIZE ERROR DISPLAY "NOT SIZE ERROR 2"
           END-ADD
           MOVE A TO A-E
           DISPLAY "A=" A-E
           STOP RUN.
