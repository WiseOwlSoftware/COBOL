      *>--- conformance-case
      *> id: 2014-DOC-A_4_3-1
      *> rules: [2014-DOC-A.4.3-1, 2014-SR-14.9.28.2-1]
      *> accept: [2014]
      *> requires: [2014-A.3-19, 2014-A.4.3, 2014-A.4.6, 2014-A.4.8, 2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:A.4.3 item 1 (?). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r3 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>TURN EC-BOUND-SET EC-BOUND-OVERFLOW CHECKING ON
       >>TURN EC-BOUND-TABLE-LIMIT EC-FLOW-SEARCH CHECKING ON
       >>TURN EC-I-O-FILE-SHARING EC-LOCALE CHECKING ON
       >>TURN EC-ORDER-NOT-SUPPORTED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECNAMES.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "SUB1"
           DISPLAY "BACK"
           CALL "SUB2"
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SET EC-BOUND-OVERFLOW
               EC-BOUND-TABLE-LIMIT EC-FLOW-SEARCH EC-I-O-FILE-SHARING
               EC-LOCALE EC-ORDER-NOT-SUPPORTED.
       D1P.
           DISPLAY "D1 " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       S SECTION.
       P1.
           RAISE EXCEPTION EC-BOUND-SET
           RAISE EXCEPTION EC-BOUND-OVERFLOW
           RAISE EXCEPTION EC-BOUND-TABLE-LIMIT
           RAISE EXCEPTION EC-FLOW-SEARCH
           RAISE EXCEPTION EC-I-O-FILE-SHARING
           RAISE EXCEPTION EC-LOCALE-MISSING
           RAISE EXCEPTION EC-ORDER-NOT-SUPPORTED
           EXIT PROGRAM.
       END PROGRAM SUB1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB2.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "IN2"
           GOBACK RAISING EXCEPTION EC-I-O-FILE-SHARING.
       END PROGRAM SUB2.
       END PROGRAM ECNAMES.
