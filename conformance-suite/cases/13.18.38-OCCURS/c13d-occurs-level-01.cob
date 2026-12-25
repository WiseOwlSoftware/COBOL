      *>--- conformance-case
      *> id: c13d-occurs-level-01
      *> rules: [SR-13.18.38.3-1, 2014-SR-13.18.38.2-1,
      *>     2002-SR-13.16.36.2-1, 1985-SR-VI.5.8.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-occurs-level-01-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR1 a): an OCCURS clause shall not be
      *> specified in an entry with level-number 01, 66, 77 or 88
      *> (§2002:13.16.36.2 SR1 and §2014:13.18.38.2 SR1 likewise). The
      *> marked entry is a level-01 entry with OCCURS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D401.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
