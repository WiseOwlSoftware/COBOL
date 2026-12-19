      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1-p6
      *> rules: [2002-GR-14.5.12.1-p6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1 p6 (Condition handling). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: level-3 exception-names for implementor-defined
      *> exceptions are defined by the implementor by creating an
      *> exception-name starting with the characters 'EC-IMP-'; what the
      *> text leaves to the implementor, which this test does not show:
      *> 'The implementor defines the action to be taken, the fatality,
      *> and when the exception is raised.' Which EC-IMP- names exist,
      *> when they are raised and what they do is the implementor's;
      *> only acceptance of EC-IMP in >>TURN is portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-IMP CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPEXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(3) VALUE 7.
       01 WS-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 5 TO WS-N
           MOVE WS-N TO WS-E
           DISPLAY "N=" WS-E
           DISPLAY "DONE"
           STOP RUN.
