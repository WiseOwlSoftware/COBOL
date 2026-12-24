      *>--- conformance-case
      *> id: suite14_table_value_carry_at_expected_number
      *> rules: [SR-13.18.63.3-23, GR-13.18.63.4-12,
      *>    2014-SR-13.18.63.2-20, 2014-GR-13.18.63.3-12]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.3 GR12: "or, in the case of a dynamic-capacity
      *> table, the expected number of occurrences, specified by its
      *> corresponding OCCURS clause, that subscript is set to 1 and the
      *> subscript for the next most inclusive dimension of the table is
      *> incremented by 1"
      *> §2014:13.18.63.2 SR20: "If the TO phrase is specified and an
      *> OCCURS clause with a DYNAMIC phrase but no TO phrase is
      *> specified in the same entry or in any superordinate entry"
      *> The dynamic table has a TO phrase in its OCCURS clause, so the
      *> subscripts of the higher level may differ in the FROM and TO
      *> phrases of the VALUE clause. The literals fill consecutive
      *> elements from (1 2): when the second subscript equals the
      *> expected number of occurrences, 3, it is set to 1 and the first
      *> is incremented, and after C the literals are used again from A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6AR8YC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          03 R OCCURS 2.
             05 X PIC X OCCURS DYNAMIC
                FROM 1 TO 3 VALUES ARE
                "-" FROM (1 1) TO (2 3)
                "A" "B" "C" FROM (1 2) TO (2 3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X(1 1) X(1 2) X(1 3)
           DISPLAY X(2 1) X(2 2) X(2 3)
           STOP RUN.
