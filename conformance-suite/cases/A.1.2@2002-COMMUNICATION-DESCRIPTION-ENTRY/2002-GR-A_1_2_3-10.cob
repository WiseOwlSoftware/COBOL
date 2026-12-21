      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-10
      *> rules: [2002-GR-A.1.2.3-10]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR10 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: GR10: MCS provides in data-name-7 the
      *> symbolic name of the source terminal; 'if the symbolic name ...
      *> is not known to the MCS, ... data-name-7 will contain spaces.';
      *> what the text leaves to the implementor, which this test does
      *> not show: The communication facility of Annex A is optional.
      *> GR4: queue names 'shall have been previously defined to the
      *> message control system', so whether QUEUE1 exists and what
      *> source a message carries rest with the MCS; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDSRC.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS CD-QUEUE
           SYMBOLIC SOURCE IS CD-SOURCE
           STATUS KEY IS CD-STATUS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO CD-SOURCE
           IF CD-SOURCE = SPACES
               DISPLAY "CD SOURCE ACCEPTED"
           ELSE
               DISPLAY "CD SOURCE WRONG"
           END-IF
           STOP RUN.
