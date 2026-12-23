      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-19
      *> rules: [2014-SR-14.9.4.2-19]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.4.2 SR19 (CALL statement). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1687 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       identification division.
       program-id. s19m.
       data division.
       working-storage section.
       01 w pic 9(4) value 1.
       procedure division.
           call "s19ms" as nested using by reference w
           stop run.
       identification division.
       program-id. s19ms common.
       data division.
       linkage section.
       01 l pic 9(4).
       procedure division using by value l.
           display "called"
           goback.
       end program s19ms.
       end program s19m.
