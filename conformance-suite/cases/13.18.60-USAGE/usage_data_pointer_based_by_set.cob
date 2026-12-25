      *>--- conformance-case
      *> id: usage_data_pointer_based_by_set
      *> rules: [2002-SR-13.16.58.2-8, 2014-SR-13.18.60.2-9,
      *>    SR-13.18.60.3-9, FMT-13.16.2, 2002-FMT-13.14.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> INITIALIZE: a statement in which the rule permits a
      *> data-pointer; it sets WA to NULL.
      *> §2002:13.16.58.2 SR8: "A data-pointer data item may be
      *> referenced explicitly only in a CALL statement, an INITIALIZE
      *> statement, an INVOKE statement, a SET statement, a relation
      *> condition, a procedure division header, the argument list of
      *> an inline invocation of a method, as an argument in a
      *> function-identifier, in the RETURNING phrase of an ALLOCATE
      *> statement, or in a FREE statement."
      *> The control of usage-data-pointer-allocated: the same program
      *> with the violation removed (the based item gets its storage by
      *> SET ADDRESS OF, which the list of the rule names).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C218.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BP USAGE POINTER BASED.
       01 WA USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           ALLOCATE 8 CHARACTERS RETURNING WA
           SET ADDRESS OF BP TO WA
           INITIALIZE WA
           IF WA = NULL DISPLAY "NULL"
           ELSE DISPLAY "WRONG: NOT NULL" END-IF
           DISPLAY "DONE"
           STOP RUN.
