      *>--- conformance-case
      *> id: 2002-SR-A_1_1_2-p1
      *> rules: [2002-SR-A.1.1.2-p1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.1.2 p1 (Communication section). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDREDEF.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS CD-QUEUE.
       01  CD-REC.
           05  R-QUEUE         PIC X(12).
           05  R-REST          PIC X(75).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "QUEUEALPHA01" TO R-QUEUE
           DISPLAY CD-QUEUE
           MOVE "BETAQUEUE-02" TO CD-QUEUE
           DISPLAY R-QUEUE
           STOP RUN.
