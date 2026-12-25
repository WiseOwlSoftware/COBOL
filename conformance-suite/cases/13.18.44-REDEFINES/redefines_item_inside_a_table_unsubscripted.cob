      *>--- conformance-case
      *> id: redefines_item_inside_a_table_unsubscripted
      *> rules: [SR-13.18.44.3-5, 2014-SR-13.18.44.2-5,
      *>    2002-SR-13.16.42.2-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR5: "The data description entry for
      *> data-name-2 shall not contain an OCCURS clause. However,
      *> data-name-2 may be subordinate to an item whose data
      *> description entry contains an OCCURS clause. In this case, the
      *> reference to data-name-2 in the REDEFINES clause shall not be
      *> subscripted. Neither the original definition nor the
      *> redefinition shall include an occurs-depending table."
      *> The control of pb1281-redefines-subscripted: the same program
      *> with the violation removed (data-name-2 is written without a
      *> subscript).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C041.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
           05 E OCCURS 3 TIMES.
           10 A PIC X(4) VALUE "ABCD".
           10 B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY B (1).
           STOP RUN.
