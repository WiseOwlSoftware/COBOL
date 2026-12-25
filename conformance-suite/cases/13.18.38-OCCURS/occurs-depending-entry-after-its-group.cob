      *>--- conformance-case
      *> id: occurs-depending-entry-after-its-group
      *> rules: [SR-13.18.38.3-22, 2014-SR-13.18.38.2-22,
      *>    2002-SR-13.16.36.2-20, 1985-SR-VI.5.8.3-10]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: occurs-depending-entry-after-its-group-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR22: "The subject of the entry may be
      *> followed within that record description only by data
      *> description entries that are subordinate to it." H follows T
      *> in the record, after the group G that holds T.
      *> Fails if the compiler looks only at the entries of the group
      *> G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCDFGF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R.
           05  G.
<<             10  T PIC X OCCURS 1 TO 3 DEPENDING ON N.
           05  H PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
