      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-12-2
      *> rules: [2014-SR-14.9.4.2-12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.4.2 SR12 (CALL statement). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1680 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       identification division.
       program-id. s12m.
       data division.
       working-storage section.
       01 g.
          05 d pic x occurs dynamic capacity in k.
       procedure division.
           call "s12x" using by content g
           stop run.
       identification division.
       program-id. s12x common.
       data division.
       linkage section.
       01 l pic x(3).
       procedure division using l.
           display "called"
           goback.
       end program s12x.
       end program s12m.
