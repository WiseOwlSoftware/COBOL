      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-4
      *> rules: [2002-SR-A.1.2.2-4]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR4 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CIN FOR INPUT.
       01 CIN-REC.
          05 CIN-QUEUE PIC X(12).
          05 CIN-REST  PIC X(75).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ORDERS" TO CIN-QUEUE.
           MOVE ALL "Z" TO CIN-REST.
           DISPLAY CIN-QUEUE "|" CIN-REST(1:3).
           STOP RUN.
