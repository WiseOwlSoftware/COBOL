      *>--- conformance-case
      *> id: 2014-GR-14_9_3_3-9
      *> rules: [2014-GR-14.9.3.3-9]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.3.3 GR9 (ALLOCATE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       identification division.
       function-id. fz.
       data division.
       linkage section.
       01 r pic x.
       procedure division returning r.
           move "z" to r
           goback.
       end function fz.
       identification division.
       program-id. al9m.
       environment division.
       configuration section.
       repository.
           function fz.
       data division.
       working-storage section.
       01 rt typedef strong.
          05 f usage function-pointer to fz.
       01 r type rt based.
       procedure division.
           allocate r
           if f of r = null display "function-pointer null" end-if
           stop run.
       end program al9m.
