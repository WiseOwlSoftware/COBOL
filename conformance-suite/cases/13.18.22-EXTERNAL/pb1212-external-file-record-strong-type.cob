      *>--- conformance-case
      *> id: pb1212-external-file-record-strong-type
      *> rules: [SR-13.18.22.3-5]
      *> flag: {kind: syntax, at: {from: 2023}, conflict: "the record
      *>    of the external file and its type"}
      *> control: pb1212-external-file-record-strong-type-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.22.3 SR5: "When a record description is an
      *> external item, any associated type declaration that is
      *> strongly typed shall also be external." Its NOTE: "This covers
      *> the situation where a file is declared as external and the
      *> associated record descriptions have TYPE clauses."
      *> The record R is external because its file is (§2023:13.18.22.4
      *> GR4b). It has no EXTERNAL clause itself. Its type ST is
      *> strongly typed and not external. A compiler that looks for the
      *> clause in the record description only accepts the program.
      *> (kb/Work PB1212; the rule is new in 2023, kb/Work PB7694.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTFREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "extfrec.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F IS EXTERNAL.
<<     01  R TYPE ST.
       WORKING-STORAGE SECTION.
<<     01  ST TYPEDEF STRONG.
           05  A PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
