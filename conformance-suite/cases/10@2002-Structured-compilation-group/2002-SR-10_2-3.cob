      *>--- conformance-case
      *> id: 2002-SR-10_2-3
      *> rules: [2002-SR-10.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.2 SR3 (Structured compilation group). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: What does 10.2 SR3 actually require of the data
      *> division in a structured compilation group (e.g., its presence,
      *> placement, or permitted sections), and what observable outcome
      *> follows when a program obeys or violates it? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCG3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-N PIC 9(3) VALUE 42.
       PROCEDURE DIVISION.
           DISPLAY WS-A
           DISPLAY WS-N
           STOP RUN.
       END PROGRAM SCG3.
