      *>--- conformance-case
      *> id: index_names_belong_to_their_table
      *> rules: [GR-14.9.39.4-1, 2002-GR-14.8.35.3-1,
      *>    2014-GR-14.9.35.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.3 GR1: "Index-names are associated with a given
      *> table by being specified in the INDEXED BY phrase of the
      *> OCCURS clause for that table."
      *>
      *> Table T1 has two index-names and table T2 one. Each SET
      *> changes the index-name it names and no other, and each
      *> index-name selects an element of the table whose OCCURS clause
      *> names it: A and C of T1, "E." of T2. SET Y1 TO X2 gives Y1 the
      *> occurrence number of X2, 3, in Y1's own table, whose elements
      *> have another length: "F.". SET Y1 DOWN BY 2 steps Y1 from 3
      *> to 1 by the elements of T2, two characters long: "D.".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1.
           05  E1 PIC X OCCURS 3 TIMES INDEXED BY X1 X2.
       01  T2.
           05  E2 PIC XX OCCURS 3 TIMES INDEXED BY Y1.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO T1.
           MOVE "D.E.F." TO T2.
           SET X1 TO 1.
           SET X2 TO 3.
           SET Y1 TO 2.
           DISPLAY E1 (X1) E1 (X2) E2 (Y1).
           SET Y1 TO X2.
           DISPLAY E1 (X1) E1 (X2) E2 (Y1).
           SET X1 UP BY 1.
           DISPLAY E1 (X1) E1 (X2) E2 (Y1).
           SET Y1 DOWN BY 2.
           DISPLAY E1 (X1) E1 (X2) E2 (Y1).
           STOP RUN.
