      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-11-2
      *> rules: [2014-SR-14.9.4.2-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.4.2 SR11 (CALL statement). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL5981 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       identification division.
       program-id. s11m.
       data division.
       working-storage section.
       01 w pic x(3) value "abc".
       procedure division.
           call "s11i" as nested using w
           display w
           stop run.
       identification division.
       program-id. s11i.
       data division.
       linkage section.
       01 l pic x any length.
       procedure division using l.
           call "s11y" returning l
           goback.
       end program s11i.
       identification division.
       program-id. s11y common.
       data division.
       linkage section.
       01 l pic x(3).
       procedure division returning l.
           move "xyz" to l
           goback.
       end program s11y.
       end program s11m.
