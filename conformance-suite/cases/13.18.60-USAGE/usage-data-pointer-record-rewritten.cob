      *>--- conformance-case
      *> id: usage-data-pointer-record-rewritten
      *> rules: [2002-SR-13.16.58.2-8, 2014-SR-13.18.60.2-9,
      *>    SR-13.18.60.3-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: usage_group_record_holding_data_pointer_rewritten
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.2 SR8: "A data-pointer data item may be
      *> referenced explicitly only in a CALL statement, an INITIALIZE
      *> statement, an INVOKE statement, a SET statement, a relation
      *> condition, a procedure division header, the argument list of
      *> an inline invocation of a method, as an argument in a
      *> function-identifier, in the RETURNING phrase of an ALLOCATE
      *> statement, or in a FREE statement."
      *> PR is an elementary data-pointer record. Writing its name in a
      *> REWRITE statement references it explicitly (ISO 2023 8.4.5), and
      *> the list of the rule does not name REWRITE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5XW3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c5xw3.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 PR USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN I-O F
           READ F
<<         REWRITE PR
           CLOSE F
           DISPLAY "DONE"
           STOP RUN.
