      *>--- conformance-case
      *> id: index_function_is_an_index_data_item
      *> rules: [GR-8.5.2.8-2, GR-8.5.2.8-p2, FMT-15.63.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.8 item 2: "An index function" is a data item of
      *> category index, and "Such an item is referred to as an index
      *> data item." MAX and MIN of index data items are index
      *> functions (§2023:15.59, §2023:15.63). D1 holds occurrence 2
      *> and D2 occurrence 4. SET takes each function where an index
      *> data item may stand, and a relation condition compares it with
      *> an index data item. The order of two index data items is the
      *> implementor's (§2023:8.8.4.2.13 item 3), so each function has
      *> one argument, whose content it returns.
      *> Fails if an index function is refused in the place of an index
      *> data item, or gives another occurrence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BIDXF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-DATA VALUE "ABCDE".
           05  T-ENT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  D1  USAGE INDEX.
       01  D2  USAGE INDEX.
       01  D3  USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 2
           SET D1 TO IX
           SET IX TO 4
           SET D2 TO IX
           SET IX TO 1
           SET IX TO FUNCTION MAX (D2)
           DISPLAY T-ENT (IX)
           SET D3 TO FUNCTION MIN (D1)
           SET IX TO D3
           DISPLAY T-ENT (IX)
           IF FUNCTION MAX (D2) = D2
               DISPLAY "MAX IS D2"
           ELSE
               DISPLAY "MAX IS NOT D2"
           END-IF
           IF FUNCTION MIN (D1) = D2
               DISPLAY "MIN IS D2"
           ELSE
               DISPLAY "MIN IS NOT D2"
           END-IF
           STOP RUN.
