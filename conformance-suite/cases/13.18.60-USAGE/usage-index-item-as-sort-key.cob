      *>--- conformance-case
      *> id: usage-index-item-as-sort-key
      *> rules: [SR-13.18.60.3-10, 2014-SR-13.18.60.2-10]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: usage_index_item_not_the_sort_key
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR10: "An index data item may be referenced
      *> explicitly only in a SEARCH or SET statement, a relation
      *> condition, an intrinsic function argument, an inline method
      *> invocation argument, the USING phrase of a procedure division
      *> header, or the USING phrase of a CALL or INVOKE statement."
      *> The index data item is the key of a table SORT, which is none
      *> of the listed places; the SORT statement itself excludes only
      *> classes boolean, object and pointer (message-tag too at 2023)
      *> as keys.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5U003.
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
<<         SORT E ON ASCENDING KEY K
           STOP RUN.
