      *>--- conformance-case
      *> id: usage_record_beside_data_pointer_written
      *> rules: [2002-SR-13.16.58.2-8, 2014-SR-13.18.60.2-9,
      *>    SR-13.18.60.3-9, SR-13.18.24.3-3, 2002-SR-13.16.22.2-3,
      *>    2014-SR-13.18.24.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.2 SR8: "A data-pointer data item may be
      *> referenced explicitly only in a CALL statement, an INITIALIZE
      *> statement, an INVOKE statement, a SET statement, a relation
      *> condition, a procedure division header, the argument list of
      *> an inline invocation of a method, as an argument in a
      *> function-identifier, in the RETURNING phrase of an ALLOCATE
      *> statement, or in a FREE statement."
      *> The control of usage-data-pointer-record-written: the same
      *> program with the violation removed (the record-name written in
      *> the statement is that of the alphanumeric record of the same
      *> file).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C209.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c5xw2.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R2 PIC X(8).
       01 PR USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "ABCDEFGH" TO R2
           WRITE R2
           CLOSE F
           DISPLAY "DONE"
           STOP RUN.
