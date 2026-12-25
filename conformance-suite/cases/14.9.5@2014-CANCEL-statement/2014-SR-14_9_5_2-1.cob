      *>--- conformance-case
      *> id: 2014-SR-14_9_5_2-1
      *> rules: [2014-SR-14.9.5.2-1, SR-14.9.5.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:14.9.5.2 SR1 (CANCEL statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       identification division.
       program-id. cnm.
       data division.
       working-storage section.
       01 nn pic n(4) value n"CNS1".
       procedure division.
           call "cns1"
           call "cns1"
           cancel nn
           call "cns1"
           stop run.
       end program cnm.
       identification division.
       program-id. cns1.
       data division.
       working-storage section.
       01 k pic 9 value 0.
       01 e pic 9.
       01  E-E PIC X.
       procedure division.
           add 1 to k
           move k to e
           MOVE E TO E-E
           display E-E
           goback.
       end program cns1.
