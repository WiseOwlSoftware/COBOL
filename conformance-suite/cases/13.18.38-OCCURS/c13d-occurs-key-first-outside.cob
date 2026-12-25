      *>--- conformance-case
      *> id: c13d-occurs-key-first-outside
      *> rules: [SR-13.18.38.3-3, 2014-SR-13.18.38.2-3,
      *>     2002-SR-13.16.36.2-3, 1985-SR-VI.5.8.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-occurs-key-first-outside-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR3: the first data-name-2 shall name the
      *> entry with the OCCURS clause or an entry subordinate to it.
      *> S, the first key, is a sibling of the table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D403.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
<<         05 T OCCURS 3 ASCENDING KEY IS S.
              10 K PIC X.
           05 S PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
