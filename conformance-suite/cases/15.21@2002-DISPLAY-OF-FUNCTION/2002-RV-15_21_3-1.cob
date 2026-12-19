      *>--- conformance-case
      *> id: 2002-RV-15_21_3-1
      *> rules: [2002-RV-15.21.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.21.3 RV1 (DISPLAY-OF function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: RV1: each national character of argument-1
      *> converted to its corresponding alphanumeric character
      *> representation, if any; what the text leaves to the
      *> implementor, which this test does not show: RV1: 'The
      *> implementor shall define the correspondence of characters
      *> between the alphanumeric character set and the national
      *> character set'. Whether N"HELLO" yields "HELLO", or any
      *> alphanumeric value at all, is left open; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSPOF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAT PIC N(5) VALUE N"HELLO".
       01 WS-ALN PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
           MOVE FUNCTION DISPLAY-OF(WS-NAT) TO WS-ALN
           MOVE FUNCTION DISPLAY-OF(WS-NAT "?") TO WS-ALN
           DISPLAY "OK"
           STOP RUN.
