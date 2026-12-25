      *>--- conformance-case
      *> id: usage_group_record_holding_data_pointer_rewritten
      *> rules: [2002-SR-13.16.58.2-8, 2014-SR-13.18.60.2-9,
      *>    SR-13.18.60.3-9]
      *> accept: {from: 2002}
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
      *> The control of usage-data-pointer-record-rewritten: the same
      *> program with the violation removed (the record is a group that
      *> holds the pointer, and the statement names the group).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C213.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c5xw3.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 PG TYPE PT.
       WORKING-STORAGE SECTION.
       01 PT IS TYPEDEF STRONG.
           05 PR USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           SET PR OF PG TO NULL
           WRITE PG
           CLOSE F
           OPEN I-O F
           READ F
           REWRITE PG
           CLOSE F
           DISPLAY "DONE"
           STOP RUN.
