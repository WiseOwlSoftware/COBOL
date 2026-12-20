      *>--- conformance-case
      *> id: 2002-GR-A_2_3_3-1
      *> rules: [2002-GR-A.2.3.3-1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.3.3 GR1 (ENABLE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR1: "When this logical connection is already in
      *> existence, or is to be handled by some other means external to
      *> this program, the ENABLE statement is not required."; what the
      *> text leaves to the implementor, which this test does not show:
      *> Annex A's communication facility is an optional element that an
      *> implementation may omit. What ENABLE connects, and the status
      *> key value it sets, depend on the MCS outside the program. A
      *> portable test can show only that the form is accepted; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENABLETST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG PIC X VALUE "Y".
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS CD-QUEUE
           STATUS KEY IS CD-STATUS
           MESSAGE COUNT IS CD-COUNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "N"
               ENABLE INPUT CD-IN
           END-IF
           DISPLAY "ENABLE ACCEPTED"
           STOP RUN.
