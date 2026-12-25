      *>--- conformance-case
      *> id: r85-indexing-without-indexed-by-subordinate-item
      *> rules: [1985-SR-VI.5.8.3-13]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-indexing-without-indexed-by-subordinate-item-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.3 SR13: "An INDEXED BY phrase is required if
      *> the subject of this entry, or an entry subordinate to this
      *> entry, is to be referenced by indexing." TN-B, subordinate
      *> to TN, is referenced by indexing, and the entry of TN has no
      *> INDEXED BY phrase.
      *> Fails if the compiler looks only at a reference to TN
      *> itself.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ISF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAR.
           05  TA PIC X OCCURS 4 TIMES INDEXED BY IA.
       01  TNR.
           05  TN OCCURS 4 TIMES.
               10  TN-A PIC X.
               10  TN-B PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IA TO 2.
<<         MOVE "B" TO TN-B (IA).
           DISPLAY "DONE".
           STOP RUN.
