      *>--- conformance-case
      *> id: renames-qualified-by-level-05-group
      *> rules: [SR-13.18.45.3-3, 2014-SR-13.18.45.2-3,
      *>    2002-SR-13.16.43.2-3, 1985-SR-VI.5.11.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: renames-qualified-by-level-05-group-ok
      *> source-format: fixed
      *>---
      * §2023:13.18.45.3 SR3: "Data-name-1 shall not be used as a
      * qualifier. Data-name-1 may be qualified only by the names of the
      * associated level 01, FD, or SD entries. Data-name-1, data-name-2
      * and data-name-3 shall not be subject to any OCCURS clauses."
      * (§2002:13.16.43.2 SR3 forbids data-name-2 and data-name-3 to have
      * or be subordinate to an OCCURS clause.)
      * This leg: data-name-1 x is qualified by the level 05 group g.
       identification division.
       program-id. RENQGR.
       data division.
       working-storage section.
       01 r. 05 g. 10 a pic x(2) value "ab". 10 b pic x(2) value "cd".
       66 x renames a thru b.
       procedure division.
<<     p1. display x of g.
           stop run.
