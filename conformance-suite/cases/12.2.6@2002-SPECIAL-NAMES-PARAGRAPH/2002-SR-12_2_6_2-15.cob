      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-15
      *> rules: [2002-SR-12.2.6.2-15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR15 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: Which names does this implementor support for
      *> code-name-1 and code-name-2 in the ALPHABET clause, and does it
      *> document them, so a program using one can be judged? Placed
      *> from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS REV-ALPHA.
       SPECIAL-NAMES.
           ALPHABET REV-ALPHA IS "Z" "Y" "X".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X VALUE "A".
       01 WS-Y PIC X VALUE "Y".
       01 WS-Z PIC X VALUE "Z".
       PROCEDURE DIVISION.
           IF WS-Z < WS-A
               DISPLAY "Z BEFORE A"
           ELSE
               DISPLAY "A BEFORE Z"
           END-IF
           IF WS-Z < WS-Y
               DISPLAY "Z BEFORE Y"
           ELSE
               DISPLAY "Y BEFORE Z"
           END-IF
           STOP RUN.
