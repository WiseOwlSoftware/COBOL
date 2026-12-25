      *>--- conformance-case
      *> id: usage-program-pointer-record-written
      *> rules: [2002-SR-13.16.58.2-7, 2014-SR-13.18.60.2-8,
      *>    SR-13.18.60.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: usage_record_beside_program_pointer_written
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.2 SR7: "A program-pointer data item may be
      *> referenced explicitly only in a CALL statement, an INITIALIZE
      *> statement, an INVOKE statement, a SET statement, a relation
      *> condition, a procedure division header, the argument list of
      *> an inline invocation of a method, and as an argument in a
      *> function-identifier."
      *> PR is an elementary program-pointer record. Writing its name
      *> in a WRITE statement references it explicitly (ISO 2023 8.4.5),
      *> and the list of the rule does not name WRITE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5XW1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c5xw1.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R2 PIC X(8).
       01 PR USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
<<         WRITE PR
           CLOSE F
           DISPLAY "DONE"
           STOP RUN.
