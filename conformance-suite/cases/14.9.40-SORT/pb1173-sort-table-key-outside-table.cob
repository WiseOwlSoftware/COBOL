      *>--- conformance-case
      *> id: pb1173-sort-table-key-outside-table
      *> rules: [SR-14.9.40.3-14, 2002-SR-14.8.36.2-14,
      *>    2014-SR-14.9.36.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1173-sort-table-key-outside-table-control
      *> source-format: fixed
      *>---
      *> kb/Work PB1173 — A TABLE SORT KEY MUST BE THE TABLE OR SUBORDINATE TO IT.
      *>   cite.py --check 14.9.40.3 "The data item identified by a key data-name shall be the same as, or subordinate
      *>     to, the data item referenced by data-name-2." -> OK §2023:14.9.40.3 SR14a
      *> OTHER-K is a separate item outside the table TE, so it is not a key of the sort of TE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173TO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TE OCCURS 3.
             10 TK PIC 9.
       01 OTHER-K PIC 9.
       PROCEDURE DIVISION.
       MAIN.
<<         SORT TE ASCENDING KEY OTHER-K
           DISPLAY "DONE"
           STOP RUN.
