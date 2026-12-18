      *>--- conformance-case
      *> id: 2002-SR-10_2-4
      *> rules: [2002-SR-10.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.2 SR4 (Structured compilation group). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: What does §10.2 SR4 actually require of a
      *> procedure division in a structured compilation group (its
      *> presence, its position, or its contents), and is any violation
      *> one a compiler must diagnose? Placed from the audit's draft,
      *> its confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCG04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "PROC DIV START".
           ADD 1 TO WS-N.
           DISPLAY "N=" WS-N.
           STOP RUN.
       END PROGRAM SCG04.
