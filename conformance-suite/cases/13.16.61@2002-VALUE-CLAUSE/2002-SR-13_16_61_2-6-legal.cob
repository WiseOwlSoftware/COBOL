      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-6-legal
      *> rules: [2002-SR-13.16.61.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR6 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-ITEM PIC 1(4) VALUE B"1010".
       01 B-ONE  PIC 1 VALUE B"1".
       PROCEDURE DIVISION.
           DISPLAY B-ITEM
           DISPLAY B-ONE
           IF B-ITEM = B"1010"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
