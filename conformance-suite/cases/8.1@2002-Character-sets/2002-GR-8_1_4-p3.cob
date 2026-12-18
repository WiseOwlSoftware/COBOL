      *>--- conformance-case
      *> id: 2002-GR-8_1_4-p3
      *> rules: [2002-GR-8.1.4-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.4 p3 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Which locale's collating order is in effect at run time when
      *> ALPHABET ... IS LOCALE names none, so that a comparison of
      *> distinct characters gives a determinable result? Placed from
      *> the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCORD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. GENERIC-COMPUTER
           PROGRAM COLLATING SEQUENCE IS LOC-ALPHA.
       SPECIAL-NAMES.
           ALPHABET LOC-ALPHA FOR ALPHANUMERIC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X(5) VALUE "APPLE".
       01 W-B PIC X(5).
       PROCEDURE DIVISION.
           MOVE "APPLE" TO W-B
           IF W-A = W-B
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF W-A < W-B OR W-A > W-B
               DISPLAY "ORDERED"
           ELSE
               DISPLAY "SAME POSITION"
           END-IF
           STOP RUN.
