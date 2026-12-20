      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-1
      *> rules: [2002-SR-A.1.2.2-1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR1 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDSECT.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS CD-QUEUE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "QUEUE-ALPHA1" TO CD-QUEUE
           DISPLAY CD-QUEUE
           DISPLAY "CD IN COMMUNICATION SECTION OK"
           STOP RUN.
