      *>--- conformance-case
      *> id: sort-table-inside-a-table-unsubscripted
      *> rules: [SR-14.9.40.3-13, 2014-SR-14.9.36.2-13]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: pb1055-table-sort-subject-subscripts-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR13 (§2014:14.9.36.2 SR13): "Subscripting shall
      *> be specified in accordance with" the clause on subscripts. As
      *> the subject of a SORT statement E has one subscript less than
      *> its OCCURS clauses (§2014:8.4.1.2.2 SR5, the NOTE), so the
      *> statement shall say which occurrence of ROW it sorts.
      *> Fails if the first inner table, or every one, is sorted in
      *> silence. (At 2002 the subscript of E itself is written too:
      *> sort-table-inside-a-table-not-subscripted.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTUNSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 ROW OCCURS 2.
             10 E PIC 9 OCCURS 3.
       PROCEDURE DIVISION.
       MAIN.
<<         SORT E ASCENDING
           DISPLAY "DONE"
           STOP RUN.
