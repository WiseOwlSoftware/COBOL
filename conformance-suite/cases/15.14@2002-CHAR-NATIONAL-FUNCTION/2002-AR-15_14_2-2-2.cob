      *>--- conformance-case
      *> id: 2002-AR-15_14_2-2-2
      *> rules: [2002-AR-15.14.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.14.2 AR2 (CHAR-NATIONAL function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Its
      *> expected outcome rests on the implementor's determination
      *> DOC-A.1-8 (the native national collating sequence has 65,536
      *> positions), not on the rule alone. Placed from written and run
      *> by inventory-2002 w3 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHRN0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-Z PIC 9 VALUE 0.
       01 WS-B PIC 9(7) VALUE 9999999.
       01 WS-C PIC N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       D1P.
           DISPLAY "RAISED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       P0.
           DISPLAY "BEFORE"
           MOVE FUNCTION CHAR-NATIONAL(WS-Z) TO WS-C
           DISPLAY "AFTER0"
           MOVE FUNCTION CHAR-NATIONAL(WS-B) TO WS-C
           DISPLAY "AFTER MAX"
           STOP RUN.
