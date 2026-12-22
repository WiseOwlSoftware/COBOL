      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-7
      *> rules: [2014-SR-14.9.4.2-7]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.4.2 SR7 (CALL statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       identification division.
       program-id. sr7m.
       environment division.
       input-output section.
       file-control.
           select f assign "sr7.dat".
       data division.
       file section.
       fd f.
       01 fr pic x(3).
       local-storage section.
       01 ls pic x(3).
       procedure division.
           open output f
           call "sr7r" as nested returning fr
           display fr
           close f
           call "sr7r" as nested returning ls
           display ls
           call "sr7k" as nested using ls
           stop run.
       identification division.
       program-id. sr7r common.
       data division.
       linkage section.
       01 r pic x(3).
       procedure division returning r.
           move "ret" to r
           goback.
       end program sr7r.
       identification division.
       program-id. sr7k.
       data division.
       working-storage section.
       linkage section.
       01 lk pic x(3).
       procedure division using lk.
           move "---" to lk
           call "sr7r" as nested returning lk
           display lk
           goback.
       end program sr7k.
       end program sr7m.
