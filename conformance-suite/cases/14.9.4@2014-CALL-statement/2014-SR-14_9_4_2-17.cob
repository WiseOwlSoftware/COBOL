      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-17
      *> rules: [2014-SR-14.9.4.2-17]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.4.2 SR17 (CALL statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       identification division.
       program-id. s17m.
       data division.
       working-storage section.
       01 k constant record.
          05 kn pic 9(4) value 5.
       01 w pic 9(4) value 3.
       01 e pic z(3)9.
       procedure division.
           call "s17c" as nested using by content kn + w
           call "s17s" as nested using by value kn + w
           move w to e
           display e
           stop run.
       identification division.
       program-id. s17s common.
       data division.
       working-storage section.
       01 e pic z(3)9.
       linkage section.
       01 l pic 9(4).
       procedure division using by value l.
           move l to e
           display e
           goback.
       end program s17s.
       identification division.
       program-id. s17c common.
       data division.
       working-storage section.
       01 e pic z(3)9.
       linkage section.
       01 l pic 9(4).
       procedure division using l.
           move l to e
           display e
           goback.
       end program s17c.
       end program s17m.
