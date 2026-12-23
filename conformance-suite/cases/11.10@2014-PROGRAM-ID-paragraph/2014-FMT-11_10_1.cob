      *>--- conformance-case
      *> id: 2014-FMT-11_10_1
      *> rules: [2014-FMT-11.10.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.10.1 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTR.
       PROCEDURE DIVISION.
           CALL "M1".
           STOP RUN.
       PROGRAM-ID. M1 RECURSIVE COMMON.
       PROCEDURE DIVISION.
           DISPLAY "OK".
       END PROGRAM M1.
       END PROGRAM OUTR.
