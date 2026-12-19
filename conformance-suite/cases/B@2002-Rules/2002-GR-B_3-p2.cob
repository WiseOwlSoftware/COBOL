      *>--- conformance-case
      *> id: 2002-GR-B_3-p2
      *> rules: [2002-GR-B.3-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:B.3 p2 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from written and run by
      *> the review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test IMPLEMENTOR: p2 only introduces the
      *> list: elements that 'depend on specific devices or on a
      *> specific processor capability, functionality, or architecture';
      *> DISPLAY of numeric item is unportable; what the text leaves to
      *> the implementor, which this test does not show: 'depend on
      *> specific devices or on a specific processor capability,
      *> functionality, or architecture': each listed element is left to
      *> the processor. p2 itself has no runtime effect, so only
      *> acceptance can be shown; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDEPB3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(9)  VALUE "DEVICE OK".
       01 WS-NUM  PIC 9(3)  VALUE 123.
       01 WS-ED   PIC ZZ9.
       PROCEDURE DIVISION.
           DISPLAY WS-TEXT
           MOVE WS-NUM TO WS-ED
           DISPLAY "NUM=" WS-ED
           STOP RUN.
