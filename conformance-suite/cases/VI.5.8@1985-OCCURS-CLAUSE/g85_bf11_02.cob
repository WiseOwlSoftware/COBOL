      *>--- conformance-case
      *> id: g85_bf11_02
      *> rules: [1985-SR-VI.5.8.3-13]
      *> flag: {kind: syntax, at: [85]}
      *> control: g85_bf11_02-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.3 SR13: "An INDEXED BY phrase is required if the
      *> subject of this entry, or an entry subordinate to this entry,
      *> is to be referenced by indexing." TN is referenced by
      *> indexing, and its OCCURS clause has no INDEXED BY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBGF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAR.
           05  TA PIC X OCCURS 4 TIMES INDEXED BY IA.
       01  TNR.
           05  TN PIC X OCCURS 4 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IA TO 2.
<<         MOVE "B" TO TN (IA).
           DISPLAY "DONE".
           STOP RUN.
