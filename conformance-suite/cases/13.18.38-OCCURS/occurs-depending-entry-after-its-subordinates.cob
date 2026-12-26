      *>--- conformance-case
      *> id: occurs-depending-entry-after-its-subordinates
      *> rules: [SR-13.18.38.3-22, 2014-SR-13.18.38.2-22,
      *>    2002-SR-13.16.36.2-20, 1985-SR-VI.5.8.3-10]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: occurs-depending-entry-after-its-subordinates-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR22: "The subject of the entry may be
      *> followed within that record description only by data
      *> description entries that are subordinate to it." A and B are
      *> subordinate to T; Z, after them, is not.
      *> Fails if the compiler looks only at the entry that stands
      *> directly after T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCDFSB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R.
<<         05  T OCCURS 1 TO 3 DEPENDING ON N.
               10  A PIC X.
               10  B PIC X.
           05  Z PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
