      *>--- conformance-case
      *> id: 2002-RV-15_3_1-p4
      *> rules: [2002-RV-15.3.1-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.3.1 p4 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: When native arithmetic is in effect, the
      *> characteristics and representation of the returned value are
      *> defined by the implementor; what the text leaves to the
      *> implementor, which this test does not show: 15.3.1 p4 leaves
      *> the characteristics and representation of a function's returned
      *> value to the implementor under native arithmetic, the default
      *> without an ARITHMETIC clause; p5 makes MOD's value an
      *> implementor approximation; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MAX PIC -(5)9.
       01 WS-LEN PIC -(5)9.
       PROCEDURE DIVISION.
           MOVE FUNCTION MAX(3 7 5) TO WS-MAX
           DISPLAY WS-MAX
           MOVE FUNCTION LENGTH("ABCD") TO WS-LEN
           DISPLAY WS-LEN
           IF FUNCTION MIN(9 4 6) = 4
              DISPLAY "MIN OK"
           ELSE
              DISPLAY "MIN BAD"
           END-IF
           STOP RUN.
