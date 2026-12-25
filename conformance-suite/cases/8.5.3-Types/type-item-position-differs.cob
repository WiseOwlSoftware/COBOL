      *>--- conformance-case
      *> id: type-item-position-differs
      *> rules: [GR-8.5.3.1-p6, 2014-GR-8.5.3-p6, 2002-GR-8.5.3-p6]
      *> flag: {kind: syntax, at: {from: 2002}, why: "Both type
      *>    declarations and the CALL are in the source text"}
      *> control: one_type_in_a_program_and_its_contained_program
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.1: two type declarations are equivalent when,
      *> among others, each elementary item has a corresponding one
      *> "starting at the same relative byte or bit position";
      *> §2014:8.5.3 and §2002:8.5.3 say "starting at the same relative
      *> byte position and having the same length in bytes". The two T
      *> have the same elementary items in the same order and the same
      *> size, but C starts at the sixth character of the one and at
      *> the seventh of the other.
      *> A compiler that compares the items in turn and never their
      *> positions fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETYPP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05  A PIC X(3).
           05  B PIC X OCCURS 2 TIMES.
           05  C PIC X(3).
           05  D PIC X OCCURS 3 TIMES.
       01  X TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO A OF X
<<         CALL "ETYPPS" AS NESTED USING X
           DISPLAY A OF X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETYPPS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  T TYPEDEF STRONG.
           05  A PIC X(3).
           05  B PIC X OCCURS 3 TIMES.
           05  C PIC X(3).
           05  D PIC X OCCURS 2 TIMES.
       01  P TYPE T.
       PROCEDURE DIVISION USING P.
       MAIN-P.
           DISPLAY A OF P
           MOVE "XYZ" TO A OF P
           GOBACK.
       END PROGRAM ETYPPS.
       END PROGRAM ETYPP.
