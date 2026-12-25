      *>--- conformance-case
      *> id: usage_index_item_not_the_sort_key
      *> rules: [SR-13.18.60.3-10, 2014-SR-13.18.60.2-10]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR10: "An index data item may be referenced
      *> explicitly only in a SEARCH or SET statement, a relation
      *> condition, an intrinsic function argument, an inline method
      *> invocation argument, the USING phrase of a procedure division
      *> header, or the USING phrase of a CALL or INVOKE statement."
      *> The control of usage-index-item-as-sort-key: the same program
      *> with the violation removed (the sort key is the alphanumeric
      *> item beside the index data item).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C029.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 3 TIMES.
               10  K USAGE INDEX.
               10  V PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 3 TO V (1)
           MOVE 1 TO V (2)
           MOVE 2 TO V (3)
           SORT E ON ASCENDING KEY V
           STOP RUN.
