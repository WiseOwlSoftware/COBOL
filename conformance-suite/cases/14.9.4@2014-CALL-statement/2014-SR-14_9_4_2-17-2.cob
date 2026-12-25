      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-17-2
      *> rules: [2014-SR-14.9.4.2-17, SR-14.9.4.3-17]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:14.9.4.2 SR17 (CALL statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       identification division.
       program-id. s17b.
       data division.
       working-storage section.
       01 k constant record.
          05 kb pic 1(4) usage bit value b"1100".
       01 b pic 1(4) usage bit value b"1010".
       01  B-E PIC X(4).
       procedure division.
           call "s17x" as nested using by content kb b-and b
           call "s17x" as nested using by content kb
           MOVE B TO B-E
           display B-E
           stop run.
       identification division.
       program-id. s17x common.
       data division.
       WORKING-STORAGE SECTION.
       01  L-E PIC X(4).
       linkage section.
       01 l pic 1(4) usage bit.
       procedure division using l.
           MOVE L TO L-E
           display L-E
           move b"0001" to l
           goback.
       end program s17x.
       end program s17b.
