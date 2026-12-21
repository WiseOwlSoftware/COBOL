      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-13
      *> rules: [2002-SR-A.1.2.2-13]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR13 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: SR13 is in the output-CD rules (SR7-SR13),
      *> where data-name-1 is DESTINATION COUNT; the test sets the input
      *> CD's SYMBOLIC QUEUE instead; what the text leaves to the
      *> implementor, which this test does not show: The CD entry
      *> belongs to the communication facility of Annex A, an optional
      *> element an implementation may omit. Whether a CD compiles at
      *> all is left open, so only acceptance and the stored value can
      *> be shown; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-EDIT PIC Z(3)9.
       COMMUNICATION SECTION.
       CD CD-OUT FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 9999 TO OUT-COUNT
           MOVE OUT-COUNT TO WS-EDIT
           DISPLAY "[" WS-EDIT "]"
           STOP RUN.
