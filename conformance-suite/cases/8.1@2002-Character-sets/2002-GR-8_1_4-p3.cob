      *>--- conformance-case
      *> id: 2002-GR-8_1_4-p3
      *> rules: [2002-GR-8.1.4-p3]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.1.4 p3 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> 8.1.4 p3: "When a locale is specified, the associated ordering
      *> is determined at runtime." Equal values compare equal under any
      *> ordering, so only acceptance of the form is portable; what the
      *> text leaves to the implementor, which this test does not show:
      *> 8.1.4 p2: "The default ordering ... is defined by the
      *> implementor"; p3: with a locale the ordering "is determined at
      *> runtime". The locale's content, and so its ordering of
      *> different values, is left to the runtime environment; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCORD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS LOC-ALPHA.
       SPECIAL-NAMES.
           ALPHABET LOC-ALPHA FOR ALPHANUMERIC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X(5) VALUE "APPLE".
       01 W-B PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
           MOVE "APPLE" TO W-B
           IF W-A = W-B
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
