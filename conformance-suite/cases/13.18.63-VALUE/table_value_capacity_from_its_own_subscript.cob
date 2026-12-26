      *>--- conformance-case
      *> id: table_value_capacity_from_its_own_subscript
      *> rules: [GR-13.18.63.4-16, 2014-GR-13.18.63.3-16]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.4 GR16 a (§2014:13.18.63.3 GR16 a): "If a TO
      *> phrase is specified in the VALUE clause, the initial capacity
      *> is increased, if necessary, to the value of the corresponding
      *> subscript-2, provided that this value does not lie outside the
      *> range defined by the minimum and expected capacity".
      *> R is the first dimension of X, so its subscript in TO (2 4) is
      *> 2: the capacity C1 is 2. The last subscript would give 4.
      *> Y is the second dimension, so its subscript in TO (1 3) is 3:
      *> the elements (1 1) to (1 3) are within the capacity and hold
      *> their literals. The first subscript would leave the capacity at
      *> 1, and the elements (1 2) and (1 3) outside the table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TVCAPSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1.
          05 R OCCURS DYNAMIC CAPACITY IN C1 FROM 1 TO 5.
             10 X PIC X OCCURS 4 VALUE "a" FROM (1 1) TO (2 4).
       01 T2.
          05 S OCCURS 2.
             10 Y PIC X OCCURS DYNAMIC FROM 1 TO 5
                VALUES "a" "b" "c" FROM (1 1) TO (1 3).
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE C1 TO E
           DISPLAY "C1 " E " " X (2 1) X (2 4)
           DISPLAY "Y  " Y (1 1) Y (1 2) Y (1 3)
           STOP RUN.
