      *>--- conformance-case
      *> id: 2014-GR-14_9_36_3-5
      *> rules: [2014-GR-14.9.36.3-5, 2002-GR-14.8.36.3-5,
      *>    GR-14.9.40.4-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.36.3 GR5 (SORT statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR5A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS REV2.
       SPECIAL-NAMES.
           ALPHABET REV IS "CBA"
           ALPHABET REV2 IS "BCA".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC A.
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY SK
               COLLATING SEQUENCE IS REV
               INPUT PROCEDURE IS FEED OUTPUT PROCEDURE IS SHOW.
           SORT SW ASCENDING KEY SK
               INPUT PROCEDURE IS FEED OUTPUT PROCEDURE IS SHOW.
           STOP RUN.
       FEED.
           MOVE "B" TO SK. RELEASE SR.
           MOVE "A" TO SK. RELEASE SR.
           MOVE "C" TO SK. RELEASE SR.
       SHOW.
           PERFORM 3 TIMES
               RETURN SW AT END CONTINUE NOT AT END DISPLAY SK
               END-RETURN
           END-PERFORM.
