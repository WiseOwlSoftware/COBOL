      *>--- conformance-case
      *> id: r85-indexing-without-indexed-by-subordinate-item-ok
      *> rules: [1985-SR-VI.5.8.3-13]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.3 SR13: "An INDEXED BY phrase is required if
      *> the subject of this entry, or an entry subordinate to this
      *> entry, is to be referenced by indexing." The program without
      *> the violation: the subscript is a literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ISO.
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
           MOVE "B" TO TN-B (2).
           DISPLAY "DONE".
           STOP RUN.
