      *>--- conformance-case
      *> id: 2014-SR-7_3_9_2-2-legal
      *> rules: [2014-SR-7.3.9.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.9.2 SR2 (DEFINE directive). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE V AS 1
       >>DEFINE V AS 1
       >>DEFINE V AS 0 + 1
       >>DEFINE V OFF
       >>DEFINE V AS 2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2OK.
       PROCEDURE DIVISION.
       >>IF V = 2
           DISPLAY "OK"
       >>END-IF
           STOP RUN.
