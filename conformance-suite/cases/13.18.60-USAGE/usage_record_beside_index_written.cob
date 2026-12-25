      *>--- conformance-case
      *> id: usage_record_beside_index_written
      *> rules: [1985-SR-VI.5.14.3-5, 2002-SR-13.16.58.2-9,
      *>    2014-SR-13.18.60.2-10, SR-13.18.60.3-10]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:13.18.60.2 SR10: "An index data item may be referenced
      *> explicitly only in a SEARCH or SET statement, a relation
      *> condition, an intrinsic function argument, an inline method
      *> invocation argument, the USING phrase of a procedure division
      *> header, or the USING phrase of a CALL or INVOKE statement."
      *> The control of usage-index-record-written: the same program
      *> with the violation removed (the record-name written in the
      *> statement is that of the alphanumeric record of the same
      *> file).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C212.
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
           MOVE "ABCDEFGH" TO R2
           WRITE R2
           CLOSE F
           DISPLAY "DONE"
           STOP RUN.
