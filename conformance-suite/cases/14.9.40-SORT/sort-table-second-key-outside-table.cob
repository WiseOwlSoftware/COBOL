      *>--- conformance-case
      *> id: sort-table-second-key-outside-table
      *> rules: [SR-14.9.40.3-14, 2014-SR-14.9.36.2-14,
      *>    2002-SR-14.8.36.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1173-sort-table-key-outside-table-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR14 a) (§2014:14.9.36.2 SR14 a),
      *> §2002:14.8.36.2 SR14 a)): the item of a key data-name is the
      *> item of data-name-2 or subordinate to it. TK, the first key,
      *> complies; OTHER-K, the second, lies outside the table. Fails if
      *> only the first key of a table SORT is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTTK2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TE OCCURS 3.
             10 TK PIC 9.
       01 OTHER-K PIC 9.
       PROCEDURE DIVISION.
       MAIN.
<<         SORT TE ASCENDING KEY TK OTHER-K
           DISPLAY "DONE"
           STOP RUN.
