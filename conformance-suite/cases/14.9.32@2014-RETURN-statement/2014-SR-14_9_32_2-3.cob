      *>--- conformance-case
      *> id: 2014-SR-14_9_32_2-3
      *> rules: [2014-SR-14.9.32.2-3]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:14.9.32.2 SR3 (RETURN statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "retst.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SR TYPE TA.
       WORKING-STORAGE SECTION.
       01 TA IS TYPEDEF STRONG.
          05 TA-K PIC X(6).
       01 W TYPE TA.
       PROCEDURE DIVISION.
       MAIN.
           SORT SF ASCENDING KEY TA-K OF SR
              INPUT PROCEDURE IS FEED OUTPUT PROCEDURE IS DRAIN
           STOP RUN.
       FEED.
           MOVE "ONE" TO TA-K OF SR. RELEASE SR.
       DRAIN.
           RETURN SF INTO W AT END CONTINUE END-RETURN
           DISPLAY "W=[" TA-K OF W "]".
