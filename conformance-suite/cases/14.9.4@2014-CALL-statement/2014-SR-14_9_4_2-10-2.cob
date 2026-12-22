      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-10-2
      *> rules: [2014-SR-14.9.4.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.4.2 SR10 (CALL statement). A refusal: the rule
      *> forbids line 18 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1679 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       identification division.
       function-id. fz is prototype.
       data division.
       linkage section.
       01 r pic x.
       procedure division returning r.
       end function fz.
       identification division.
       program-id. s10f.
       environment division.
       configuration section.
       repository.
           function fz.
       data division.
       working-storage section.
       01 p usage function-pointer to fz.
       procedure division.
           call "s10y" using by reference p
           stop run.
       end program s10f.
       identification division.
       program-id. s10y.
       environment division.
       configuration section.
       repository.
           function fz.
       data division.
       linkage section.
       01 l usage function-pointer to fz.
       procedure division using l.
           display "called"
           goback.
       end program s10y.
