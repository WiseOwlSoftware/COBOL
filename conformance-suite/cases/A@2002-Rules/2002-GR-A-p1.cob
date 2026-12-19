      *>--- conformance-case
      *> id: 2002-GR-A-p1
      *> rules: [2002-GR-A-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A p1 (?). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test IMPLEMENTOR: A p2: "The
      *> communications facility is an optional element in this
      *> International Standard"; the CD entry and its data items exist
      *> only where it is implemented; what the text leaves to the
      *> implementor, which this test does not show: A p2 and 3.1 make
      *> Annex A optional: an implementation may omit the whole
      *> communications facility, so it may refuse the COMMUNICATION
      *> SECTION. The test also DISPLAYs IN-COUNT, an unedited numeric
      *> item; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMMTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-COUNT PIC -(5)9.
       COMMUNICATION SECTION.
       CD  CD-IN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           MESSAGE COUNT IS IN-COUNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDEFGHIJKL" TO IN-QUEUE
           MOVE 42 TO IN-COUNT
           MOVE IN-COUNT TO WS-COUNT
           DISPLAY IN-QUEUE
           DISPLAY WS-COUNT
           STOP RUN.
