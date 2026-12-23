      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-22
      *> rules: [2014-SR-14.9.4.2-22]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.4.2 SR22 (CALL statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       identification division.
       program-id. s22m.
       data division.
       working-storage section.
       01 o usage object reference.
       procedure division.
           call "s22s" as nested using by value o
           stop run.
       identification division.
       program-id. s22s common.
       data division.
       linkage section.
       01 l usage object reference.
       procedure division using by value l.
           if l = null display "null object" end-if
           goback.
       end program s22s.
       end program s22m.
