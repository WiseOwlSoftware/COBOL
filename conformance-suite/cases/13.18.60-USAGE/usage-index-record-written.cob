      *>--- conformance-case
      *> id: usage-index-record-written
      *> rules: [1985-SR-VI.5.14.3-5, 2002-SR-13.16.58.2-9,
      *>    2014-SR-13.18.60.2-10, SR-13.18.60.3-10]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: usage_record_beside_index_written
      *> source-format: fixed
      *>---
      *> §2014:13.18.60.2 SR10: "An index data item may be referenced
      *> explicitly only in a SEARCH or SET statement, a relation
      *> condition, an intrinsic function argument, an inline method
      *> invocation argument, the USING phrase of a procedure division
      *> header, or the USING phrase of a CALL or INVOKE statement."
      *> PR is an elementary index record. Writing its name in a WRITE
      *> statement references it explicitly (ISO 2023 8.4.5), and the
      *> list of the rule does not name WRITE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5XI1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c5xi1.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R2 PIC X(8).
       01 PR USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
<<         WRITE PR
           CLOSE F
           DISPLAY "DONE"
           STOP RUN.
