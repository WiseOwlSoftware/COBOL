      *>--- conformance-case
      *> id: 2002-GR-7-p6
      *> rules: [2002-GR-7-p6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7 p6 (Compiler directing facility). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: The implementor defines the stage during which
      *> actions associated with listings, if any, take place; what the
      *> text leaves to the implementor, which this test does not show:
      *> §7 p6: 'The implementor defines the stage during which actions
      *> associated with listings, if any, take place.' Whether a
      *> listing exists and when it is acted on are left open, so only
      *> acceptance of >>LISTING/>>PAGE is portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LISTRULE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(2) VALUE 5.
       01 WS-E PIC Z9.
       PROCEDURE DIVISION.
       >>LISTING OFF
           ADD 3 TO WS-A
       >>LISTING ON
       >>PAGE
           MOVE WS-A TO WS-E
           DISPLAY "A=" WS-E
           DISPLAY "LISTING DONE"
           STOP RUN.
