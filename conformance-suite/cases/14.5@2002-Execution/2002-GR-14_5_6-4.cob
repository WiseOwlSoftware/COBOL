      *>--- conformance-case
      *> id: 2002-GR-14_5_6-4
      *> rules: [2002-GR-14.5.6-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.6 GR4 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Which LC_COLLATE ordering does the locale tied to an ALPHABET
      *> ... IS LOCALE name give, so that any unequal comparison has an
      *> output fixed by the standard rather than by the runtime locale?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLLLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. GENERIC-COMPUTER
           PROGRAM COLLATING SEQUENCE IS LOC-ALPHA.
       SPECIAL-NAMES.
           ALPHABET LOC-ALPHA FOR ALPHANUMERIC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(5) VALUE "HELLO".
       01  W-B PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF W-A = W-B
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF W-A < W-B
               DISPLAY "LESS"
           ELSE
               DISPLAY "NOT LESS"
           END-IF
           IF W-A > W-B
               DISPLAY "GREATER"
           ELSE
               DISPLAY "NOT GREATER"
           END-IF
           STOP RUN.
