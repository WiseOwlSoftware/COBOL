      *>--- conformance-case
      *> id: evaluate-second-object-of-a-set-invalid
      *> rules: [1985-SR-VI.6.13.3-6, 2002-SR-14.8.12.2-7,
      *>    2014-SR-14.9.12.2-7, SR-14.9.13.3-7]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: evaluate-second-object-of-a-set-invalid-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 (§2014:14.9.12.2, §2002:14.8.12.2) SR7 and
      *> §1985:VI.6.13.3 SR6: each selection object corresponds to the
      *> selection subject "having the same ordinal position"; b) TRUE
      *> as an object shall correspond to a condition, TRUE or FALSE.
      *> The first TRUE does: N = 5 is a condition. The second does
      *> not: X is a data item. The control has a literal there. Fails
      *> if only the first pair is checked, or if each object is checked
      *> against the first subject.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVSECOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 5.
       01  X PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
<<         EVALUATE N = 5 ALSO X WHEN TRUE ALSO TRUE
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE.
           STOP RUN.
