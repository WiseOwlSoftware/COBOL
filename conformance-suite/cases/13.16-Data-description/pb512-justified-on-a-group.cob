      *>--- conformance-case
      *> id: pb512-justified-on-a-group
      *> rules: [2002-SR-13.14.2-11, 2014-SR-13.16.2-11, SR-13.16.3-11,
      *>    SR-13.18.32.3-1, 2014-SR-13.18.32.2-1,
      *>    2002-SR-13.16.30.2-1, 1985-GR-VI.5.3.4-1,
      *>    1985-SR-VI.5.6.3-1]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "the JUSTIFIED clause and the subordinate entries that
      *>    make the item a group are both in the source text"}
      *> control: pb512-justified-on-a-group-ok
      *> source-format: fixed
      *>---
      *> ISO 13.16.3 SR11: "The PICTURE, JUSTIFIED, and BLANK WHEN ZERO clauses may be specified only for an
      *> elementary data item." G has a subordinate entry, so it is not elementary (8.5.1.3.1). Before the
      *> clause-placement screen the clause was accepted and INERT - the MOVE below stored 'ab   ', neither the
      *> right-justified value the clause names nor a diagnostic (kb/Work PB512). 85-era; all four editions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB512JOG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  G JUSTIFIED RIGHT.
           05  A PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ab" TO G
           DISPLAY "G=[" G "]"
           STOP RUN.
