      *>--- conformance-case
      *> id: 2002-FMT-15_53_1
      *> rules: [2002-FMT-15.53.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.53.1 (NATIONAL-OF function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: 15.53.3 RV1: each alphanumeric character in
      *> argument-1 is converted to its corresponding national coded
      *> character set representation; what the text leaves to the
      *> implementor, which this test does not show: RV1: 'The
      *> implementor defines the correspondence of characters.' So
      *> whether NATIONAL-OF("ABC") equals N"ABC", and what DISPLAY-OF
      *> gives back, is the implementor's choice. Only acceptance of the
      *> format and a non-empty result are portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATOF.
       PROCEDURE DIVISION.
           IF FUNCTION LENGTH (FUNCTION NATIONAL-OF ("ABC")) > 0
              DISPLAY "FORM 1 OK"
           ELSE
              DISPLAY "FORM 1 EMPTY"
           END-IF
           IF FUNCTION LENGTH (FUNCTION NATIONAL-OF ("ABC" N"?"))
              > 0
              DISPLAY "FORM 2 OK"
           ELSE
              DISPLAY "FORM 2 EMPTY"
           END-IF
           STOP RUN.
