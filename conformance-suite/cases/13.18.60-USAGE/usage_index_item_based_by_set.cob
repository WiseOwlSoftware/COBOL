      *>--- conformance-case
      *> id: usage_index_item_based_by_set
      *> rules: [2002-SR-13.16.58.2-9, 2014-SR-13.18.60.2-10,
      *>    SR-13.18.60.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.60.2 SR10: "An index data item may be referenced
      *> explicitly only in a SEARCH or SET statement, a relation
      *> condition, an intrinsic function argument, an inline method
      *> invocation argument, the USING phrase of a procedure division
      *> header, or the USING phrase of a CALL or INVOKE statement."
      *> The control of usage-index-allocated: the same program with
      *> the violation removed (the based item gets its storage by SET
      *> ADDRESS OF, which the list of the rule names).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C220.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BP USAGE INDEX BASED.
       01 WA USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           ALLOCATE 8 CHARACTERS RETURNING WA
           SET ADDRESS OF BP TO WA
           DISPLAY "DONE"
           STOP RUN.
