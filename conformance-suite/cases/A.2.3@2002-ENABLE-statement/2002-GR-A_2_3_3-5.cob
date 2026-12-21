      *>--- conformance-case
      *> id: 2002-GR-A_2_3_3-5
      *> rules: [2002-GR-A.2.3.3-5]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.3.3 GR5 (ENABLE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR5: with OUTPUT the logical paths are activated
      *> for destinations in data-name-5 occurrences up to data-name-1;
      *> the format has no WITH KEY phrase; what the text leaves to the
      *> implementor, which this test does not show: Annex A, the
      *> communication facility, is optional, so an implementation may
      *> omit it. Activating MCS logical paths is not something DISPLAY
      *> can show, and GR1 allows a connection 'handled by some other
      *> means external'; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENBLOUT.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           DESTINATION TABLE OCCURS 3 TIMES INDEXED BY OUT-IX
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 2 TO OUT-COUNT
           MOVE "TERM1" TO OUT-DEST (1)
           MOVE "TERM2" TO OUT-DEST (2)
           MOVE "TERM3" TO OUT-DEST (3)
           ENABLE OUTPUT OUT-CD
           DISPLAY "ENABLED"
           STOP RUN.
