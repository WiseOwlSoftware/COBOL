      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-13
      *> rules: [2002-SR-A.1.2.2-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.2 SR13 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           MESSAGE COUNT IS IN-COUNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "q#1 any*val!" TO IN-QUEUE
           DISPLAY "[" IN-QUEUE "]"
           STOP RUN.
