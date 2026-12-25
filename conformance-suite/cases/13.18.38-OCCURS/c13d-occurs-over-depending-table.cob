      *>--- conformance-case
      *> id: c13d-occurs-over-depending-table
      *> rules: [SR-13.18.38.3-1, 2014-SR-13.18.38.2-1,
      *>     2002-SR-13.16.36.2-1, 1985-SR-VI.5.8.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-occurs-over-depending-table-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR1 b): an OCCURS clause shall not be
      *> specified in an entry that has an occurs-depending table
      *> subordinate to it (§2002:13.16.36.2 SR1 calls it a
      *> variable-occurrence data item). The marked line holds the
      *> OCCURS clause of G and the OCCURS DEPENDING entry under G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D402.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R.
<<         05 G OCCURS 2. 10 E PIC X OCCURS 1 TO 3 DEPENDING N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
