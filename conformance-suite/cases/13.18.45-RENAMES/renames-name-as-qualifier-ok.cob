      *>--- conformance-case
      *> id: renames-name-as-qualifier-ok
      *> rules: [SR-13.18.45.3-3, 2014-SR-13.18.45.2-3,
      *>    2002-SR-13.16.43.2-3, 1985-SR-VI.5.11.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      * The control of renames-name-as-qualifier: the same program without
      * the violation, accepted.
       identification division.
       program-id. C25142D26E.
       data division.
       working-storage section.
       01 r. 05 g. 10 a pic x(2) value "ab". 10 b pic x(2) value "cd".
       66 x renames a thru b.
       procedure division.
       p1. display a of g.
           stop run.
