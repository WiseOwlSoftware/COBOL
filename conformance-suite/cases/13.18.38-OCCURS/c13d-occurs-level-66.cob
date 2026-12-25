      *>--- conformance-case
      *> id: c13d-occurs-level-66
      *> rules: [SR-13.18.38.3-1, 2014-SR-13.18.38.2-1,
      *>     2002-SR-13.16.36.2-1, 1985-SR-VI.5.8.3-1, SR-13.18.45.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-occurs-level-66-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR1 a) (§1985:VI.5.8.3 SR1): an OCCURS
      *> clause shall not be specified in an entry with level-number
      *> 01, 66, 77 or 88. The marked entry has level 66.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D432.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 A PIC X.
           05 B PIC X.
<<     66  C RENAMES A THRU B OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
