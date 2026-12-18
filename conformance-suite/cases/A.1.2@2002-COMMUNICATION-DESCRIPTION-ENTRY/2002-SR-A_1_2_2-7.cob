      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-7
      *> rules: [2002-SR-A.1.2.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.2 SR7 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDORD.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           STATUS KEY IS IN-STAT
           TEXT LENGTH IS IN-LEN
           SYMBOLIC QUEUE IS IN-QUEUE
           END KEY IS IN-END.
       PROCEDURE DIVISION.
           MOVE "99" TO IN-STAT
           MOVE 42 TO IN-LEN
           MOVE "3" TO IN-END
           DISPLAY IN-STAT
           DISPLAY IN-LEN
           DISPLAY IN-END
           STOP RUN.
