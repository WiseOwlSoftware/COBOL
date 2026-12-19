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
      *> verdict on the earlier test IMPLEMENTOR: A p1: the
      *> communications facility provides the ability to access,
      *> process, and create messages; A p2: it is an optional element;
      *> what the text leaves to the implementor, which this test does
      *> not show: A p2: 'The communications facility is an optional
      *> element in this International Standard'; 3.1 says Annex A is
      *> optional. Whether a CD or COMMUNICATION SECTION compiles at all
      *> is left open, so no output of it is portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMMTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-MSG PIC X(12) VALUE "ABCDEFGHIJKL".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-MSG
           STOP RUN.
