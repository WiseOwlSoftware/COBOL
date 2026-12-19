      *>--- conformance-case
      *> id: 2002-AR-15_53_2-1
      *> rules: [2002-AR-15.53.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.53.2 AR1 (NATIONAL-OF function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: 15.53.2 AR1: Argument-1 shall be of class
      *> alphabetic or class alphanumeric. Both a PIC A and a PIC X
      *> argument are valid forms of the function; what the text leaves
      *> to the implementor, which this test does not show: 15.53.3 RV1:
      *> 'The implementor defines the correspondence of characters.'
      *> Whether NATIONAL-OF("ABC") equals the national literal N"ABC"
      *> depends on that implementor-defined mapping; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATOF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ALPHA PIC A(3) VALUE "XYZ".
       01 WS-ALNUM PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           IF FUNCTION NATIONAL-OF(WS-ALNUM)
              = FUNCTION NATIONAL-OF("ABC")
               DISPLAY "ALNUM OK"
           ELSE
               DISPLAY "ALNUM BAD"
           END-IF
           IF FUNCTION NATIONAL-OF(WS-ALPHA)
              = FUNCTION NATIONAL-OF("XYZ")
               DISPLAY "ALPHA OK"
           ELSE
               DISPLAY "ALPHA BAD"
           END-IF
           STOP RUN.
