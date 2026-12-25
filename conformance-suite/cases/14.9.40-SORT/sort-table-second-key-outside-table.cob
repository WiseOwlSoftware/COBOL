      *>--- conformance-case
      *> id: sort-table-second-key-outside-table
      *> rules: [SR-14.9.40.3-14, 2002-SR-14.8.36.2-14,
      *>    2014-SR-14.9.36.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sort-table-second-key-outside-table-ok
      *> source-format: fixed
      *>---
      *> §2002:14.8.36.2 SR14 a) (§2014:14.9.36.2 SR14 a), §2023:14.9.40.3
      *> SR14 a)): "The data item identified by a key data-name shall be
      *> the same as, or subordinate to, the data item referenced by
      *> data-name-2." TK, the first key, is in the table TE; OTHER-K,
      *> the second, is an item outside it. Fails if only the first key
      *> of the KEY phrase is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTK2ND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TE OCCURS 3.
             10 TK PIC 9.
             10 TX PIC 9.
       01 OTHER-K PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "222119" TO TBL
           MOVE 5 TO OTHER-K
<<         SORT TE ASCENDING KEY TK OTHER-K
           DISPLAY TBL
           STOP RUN.
