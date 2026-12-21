      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-1
      *> rules: [2002-GR-A.1.2.3-1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR1 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: GR1: input CD information is communication
      *> between the MCS and the program, not from the terminal; GR2 k)
      *> data-name-11 is an unsigned 6-digit integer at 82-87; what the
      *> text leaves to the implementor, which this test does not show:
      *> The communication facility is Annex A, an optional element an
      *> implementation may omit, so a CD entry need not be accepted.
      *> Also DISPLAY CD-COUNT shows an unedited numeric item whose
      *> device form is the implementor's; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDINFO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT-ED PIC -(5)9.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS CD-QUEUE
           MESSAGE COUNT IS CD-COUNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "INQUEUE" TO CD-QUEUE
           MOVE 42 TO CD-COUNT
           MOVE CD-COUNT TO WS-COUNT-ED
           DISPLAY "[" CD-QUEUE "]"
           DISPLAY WS-COUNT-ED
           STOP RUN.
