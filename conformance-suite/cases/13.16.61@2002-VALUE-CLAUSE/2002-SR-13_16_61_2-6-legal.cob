      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-6-legal
      *> rules: [SR-13.18.63.3-10, 2002-SR-13.16.61.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR6 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR6:
      *> 'literals in the VALUE clause shall be boolean literals'; the
      *> test DISPLAYs boolean items B-ITEM and B-ONE, whose displayed
      *> form the portability rules exclude; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.63.3 SR10 keeps the rule. Fails if a boolean
      *> literal is refused, or gives another value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-ITEM PIC 1(4) VALUE B"1010".
       01 B-ONE  PIC 1 VALUE B"1".
       PROCEDURE DIVISION.
           IF B-ITEM = B"1010"
               DISPLAY "B-ITEM 1010"
           ELSE
               DISPLAY "B-ITEM OTHER"
           END-IF
           IF B-ONE = B"1"
               DISPLAY "B-ONE 1"
           ELSE
               DISPLAY "B-ONE OTHER"
           END-IF
           STOP RUN.
