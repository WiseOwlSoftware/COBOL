      *>--- conformance-case
      *> id: 2002-GR-14_5_1-p2
      *> rules: [2002-GR-14.5.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.1 p2 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> What observable program behaviour, if any, does the 2002 text
      *> tie to a runtime module containing one versus several runtime
      *> elements, so that a wrong implementation of this definition
      *> would show? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
           DISPLAY "OUTER START"
           CALL "INNERP"
           DISPLAY "OUTER END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
           DISPLAY "INNER RUN"
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
