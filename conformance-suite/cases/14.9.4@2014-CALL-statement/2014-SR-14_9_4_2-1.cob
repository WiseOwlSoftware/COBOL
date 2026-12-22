      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-1
      *> rules: [2014-SR-14.9.4.2-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.4.2 SR1 (CALL statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       identification division.
       program-id. sr1m.
       data division.
       working-storage section.
       01 nn pic n(4) value n"SR1S".
       01 ng group-usage national.
          05 ng1 pic n(4) value n"SR1S".
       procedure division.
           call nn
           call ng
           stop run.
       identification division.
       program-id. sr1s common.
       procedure division.
           display "called"
           goback.
       end program sr1s.
       end program sr1m.
