      *>--- conformance-case
      *> id: usage-program-pointer-allocated
      *> rules: [2002-SR-13.16.58.2-7, 2014-SR-13.18.60.2-8,
      *>    SR-13.18.60.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: usage_program_pointer_based_by_set
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.2 SR7: "A program-pointer data item may be
      *> referenced explicitly only in a CALL statement, an INITIALIZE
      *> statement, an INVOKE statement, a SET statement, a relation
      *> condition, a procedure division header, the argument list of
      *> an inline invocation of a method, and as an argument in a
      *> function-identifier."
      *> BP is a based elementary program-pointer item. An ALLOCATE
      *> statement that names it as data-name-1 references it
      *> explicitly (ISO 2023 8.4.5), and the list of the rule does not
      *> name that place.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5XAL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BP USAGE PROGRAM-POINTER BASED.
       01 WA USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
<<         ALLOCATE BP
           DISPLAY "DONE"
           STOP RUN.
