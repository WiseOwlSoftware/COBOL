      *>--- conformance-case
      *> id: sort-table-second-key-outside-the-table
      *> rules: [SR-14.9.40.3-14, 2014-SR-14.9.36.2-14,
      *>    2002-SR-14.8.36.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sort-table-second-key-outside-the-table-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR14 a) (§2014:14.9.36.2 SR14 a),
      *> §2002:14.8.36.2 SR14 a)): "The data item identified by a key
      *> data-name shall be the same as, or subordinate to, the data
      *> item referenced by data-name-2." The first key of the marked
      *> SORT statement, TK, is subordinate to the table TE. The second
      *> one, OTHER-K, is not. Fails if only the first key of the KEY
      *> phrase is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRT2KEY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TE OCCURS 3.
             10 TK PIC 9.
             10 TV PIC 9.
       01 OTHER-K PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "211211" TO TBL
<<         SORT TE ASCENDING KEY TK OTHER-K
           DISPLAY TBL
           STOP RUN.
