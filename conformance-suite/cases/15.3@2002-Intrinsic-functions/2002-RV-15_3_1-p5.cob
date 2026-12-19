      *>--- conformance-case
      *> id: 2002-RV-15_3_1-p5
      *> rules: [2002-RV-15.3.1-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.3.1 p5 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: When native arithmetic is in effect and an
      *> equivalent arithmetic expression is specified, the value
      *> returned is an implementor-defined approximation of the value
      *> of that expression; what the text leaves to the implementor,
      *> which this test does not show: 15.3.1 p5 makes the value under
      *> ARITHMETIC IS NATIVE 'an implementor-defined approximation',
      *> with no bound; p4 leaves 'characteristics and representation'
      *> to the implementor. A result within 0.01 of 3 or 4 is not
      *> required; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATARITH.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC S9(3)V9(2) VALUE 2.50.
       01 WS-R PIC S9(3)V9(2) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-R = FUNCTION MEAN(2 4)
               ON SIZE ERROR CONTINUE
           END-COMPUTE
           COMPUTE WS-R = FUNCTION SUM(1.5 WS-X)
               ON SIZE ERROR CONTINUE
           END-COMPUTE
           DISPLAY "NATIVE FORM ACCEPTED"
           STOP RUN.
