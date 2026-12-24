      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-13-2
      *> rules: [2002-GR-A.1.2.3-13]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR13 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDSTAT.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS CD-QUEUE
           STATUS KEY IS CD-STATUS
           MESSAGE COUNT IS CD-COUNT.
       PROCEDURE DIVISION.
       P1.
           MOVE "NOSUCHQUEUE" TO CD-QUEUE.
           ACCEPT CDIN MESSAGE COUNT.
           DISPLAY CD-STATUS.
           STOP RUN.
