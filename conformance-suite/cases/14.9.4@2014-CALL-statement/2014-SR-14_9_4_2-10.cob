      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-10
      *> rules: [2014-SR-14.9.4.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.4.2 SR10 (CALL statement). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1679 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       identification division.
       program-id. s10p.
       data division.
       working-storage section.
       01 p usage program-pointer.
       procedure division.
           call "s10x" using by reference p
           stop run.
       identification division.
       program-id. s10x common.
       data division.
       linkage section.
       01 l usage program-pointer.
       procedure division using l.
           display "called"
           goback.
       end program s10x.
       end program s10p.
