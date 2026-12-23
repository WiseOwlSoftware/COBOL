      *>--- conformance-case
      *> id: 2014-GR-14_9_4_3-9
      *> rules: [2014-GR-14.9.4.3-9]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.4.3 GR9 (CALL statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       identification division.
       program-id. gr9m.
       environment division.
       input-output section.
       file-control.
           select f assign "gr9s.dat".
       data division.
       file section.
       fd f.
       01 fr pic x(3).
       working-storage section.
       01 ws pic x(3) value "ccc".
       local-storage section.
       01 ls pic x(3) value "bbb".
       procedure division.
           open output f
           move "aaa" to fr
           call "gr9s" as nested using fr
           call "gr9s" as nested using ls
           call "gr9o" as nested using ws
           display fr ls ws
           close f
           stop run.
       identification division.
       program-id. gr9s common.
       data division.
       linkage section.
       01 p pic x(3).
       procedure division using p.
           move "new" to p
           goback.
       end program gr9s.
       identification division.
       program-id. gr9o.
       data division.
       linkage section.
       01 q pic x(3).
       procedure division using q.
           call "gr9s" as nested using q
           goback.
       end program gr9o.
       end program gr9m.
