      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-13
      *> rules: [2002-GR-A.1.2.3-13]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR13 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: Table A.1: ACCEPT MESSAGE COUNT may set 00,
      *> 20 (queues unknown) or 9x Implementor-defined status; GR4 names
      *> "previously defined to the message control system"; what the
      *> text leaves to the implementor, which this test does not show:
      *> The communication facility of Annex A is optional, so no
      *> compiler must accept a CD. Whether "NOSUCHQ" is known depends
      *> on what was "previously defined to the MCS", outside the
      *> program. The 9x status is "Implementor-defined status"; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDSTAT.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS WS-Q
           STATUS KEY IS WS-STAT
           MESSAGE COUNT IS WS-CNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ZZ" TO WS-STAT
           DISPLAY WS-STAT
           DISPLAY "DONE"
           STOP RUN.
