      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-6
      *> rules: [2002-SR-A.1.2.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.2 SR6 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           IN-QUEUE FILLER FILLER FILLER FILLER FILLER
           FILLER IN-LEN FILLER IN-STAT FILLER.
       PROCEDURE DIVISION.
           MOVE "ORDERS" TO IN-QUEUE
           MOVE 42 TO IN-LEN
           MOVE "00" TO IN-STAT
           DISPLAY "[" IN-QUEUE "]"
           DISPLAY IN-LEN
           DISPLAY IN-STAT
           STOP RUN.
