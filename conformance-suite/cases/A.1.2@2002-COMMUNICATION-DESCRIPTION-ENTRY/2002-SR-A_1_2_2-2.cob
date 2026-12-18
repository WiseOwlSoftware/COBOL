      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-2
      *> rules: [2002-SR-A.1.2.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.2 SR2 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDPROG.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-IN FOR INITIAL INPUT.
       PROCEDURE DIVISION.
           DISPLAY "ONE INITIAL CD OK"
           STOP RUN.
       END PROGRAM CDPROG.
