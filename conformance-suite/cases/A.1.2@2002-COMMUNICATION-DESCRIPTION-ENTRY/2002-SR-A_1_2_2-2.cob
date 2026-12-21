      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-2
      *> rules: [2002-SR-A.1.2.2-2]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR2 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: SR2: INITIAL may be specified in only one CD
      *> entry; SR4: if neither option is used, a level 01 data
      *> description entry shall follow the CD entry (the test breaks
      *> this); what the text leaves to the implementor, which this test
      *> does not show: SR2 lies in Annex A, the communication facility,
      *> which is optional (and obsolete): an implementation may omit
      *> it, so no program using a CD must be accepted. Only acceptance
      *> of one INITIAL CD can be shown; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDPROG.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-IN FOR INITIAL INPUT
           SYMBOLIC QUEUE IS CD-QUEUE
           STATUS KEY IS CD-STATUS.
       PROCEDURE DIVISION.
           DISPLAY "ONE INITIAL CD OK"
           STOP RUN.
       END PROGRAM CDPROG.
