      *>--- conformance-case
      *> id: usage_program_pointer_based_by_set
      *> rules: [2002-SR-13.16.58.2-7, 2014-SR-13.18.60.2-8,
      *>    SR-13.18.60.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.2 SR7: "A program-pointer data item may be
      *> referenced explicitly only in a CALL statement, an INITIALIZE
      *> statement, an INVOKE statement, a SET statement, a relation
      *> condition, a procedure division header, the argument list of
      *> an inline invocation of a method, and as an argument in a
      *> function-identifier."
      *> The control of usage-program-pointer-allocated: the same
      *> program with the violation removed (the based item gets its
      *> storage by SET ADDRESS OF, which the list of the rule names).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C219.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BP USAGE PROGRAM-POINTER BASED.
       01 WA USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           ALLOCATE 8 CHARACTERS RETURNING WA
           SET ADDRESS OF BP TO WA
           DISPLAY "DONE"
           STOP RUN.
