      *>--- conformance-case
      *> id: 2014-GR-8_1_2_1-3
      *> rules: [2014-GR-8.1.2.1-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.1.2.1 GR3 (COBOL character repertoire). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       identification division.
       program-id. lc14low.
       >>turn ec-size checking on
       data division.
       working-storage section.
       01 Item-A pic x(3) value "aBc".
       01 N-A pic n(2) usage national value n"aB".
       01 h pic x(2) value x"4a4b".
       01 e pic zz9.9 value " 12.5".
       01 t pic z,zz9cr.
       procedure division.
       main-para.
           if item-a = "ABC" display "SAME" else display "DIFF".
           if ITEM-a = "aBc" display "SAME" else display "DIFF".
           if n-a = N"AB" display "SAME" else display "DIFF".
           if N-a = n"aB" display "SAME" else display "DIFF".
           display h.
           move -7 to T.
           display t.
           display function upper-case(Item-a).
           stop run.
