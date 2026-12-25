      *>--- conformance-case
      *> id: usage-index-allocated
      *> rules: [2002-SR-13.16.58.2-9, 2014-SR-13.18.60.2-10,
      *>    SR-13.18.60.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: usage_index_item_based_by_set
      *> source-format: fixed
      *>---
      *> §2014:13.18.60.2 SR10: "An index data item may be referenced
      *> explicitly only in a SEARCH or SET statement, a relation
      *> condition, an intrinsic function argument, an inline method
      *> invocation argument, the USING phrase of a procedure division
      *> header, or the USING phrase of a CALL or INVOKE statement."
      *> BP is a based elementary index data item. An ALLOCATE
      *> statement that names it as data-name-1 references it
      *> explicitly (ISO 2023 8.4.5), and the list of the rule does not
      *> name that place.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5XAL3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BP USAGE INDEX BASED.
       01 WA USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
<<         ALLOCATE BP
           DISPLAY "DONE"
           STOP RUN.
