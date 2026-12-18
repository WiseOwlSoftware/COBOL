      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-3
      *> rules: [2002-SR-A.1.2.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.2 SR3 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDORDER.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CM-IN FOR INPUT
           MESSAGE COUNT IS MC
           STATUS KEY IS SK
           SYMBOLIC QUEUE IS SQ.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "QUEUEA" TO SQ
           MOVE 7 TO MC
           MOVE "00" TO SK
           DISPLAY SQ(1:6)
           DISPLAY MC
           DISPLAY SK
           STOP RUN.
