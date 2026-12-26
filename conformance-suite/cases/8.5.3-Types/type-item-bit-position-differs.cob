      *>--- conformance-case
      *> id: type-item-bit-position-differs
      *> rules: [GR-8.5.3.1-p6]
      *> flag: {kind: syntax, at: {from: 2023}, why: "Both type
      *>    declarations and the CALL are in the source text"}
      *> control: type_items_at_the_same_bit_positions
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.1: two type declarations are equivalent when,
      *> among others, each elementary item has a corresponding one
      *> "starting at the same relative byte or bit position". The two
      *> T have the same items in the same order, seven bits after A in
      *> one byte, but the item C starts at the third bit of that byte
      *> in the one and at the fourth in the other.
      *> A compiler that compares byte positions alone fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETYBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05  A PIC X(3).
           05  B PIC 1 USAGE BIT OCCURS 2 TIMES.
           05  C PIC 1(2) USAGE BIT.
           05  D PIC 1 USAGE BIT OCCURS 3 TIMES.
       01  X TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO A OF X
<<         CALL "ETYBPS" AS NESTED USING X
           DISPLAY A OF X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETYBPS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  T TYPEDEF STRONG.
           05  A PIC X(3).
           05  B PIC 1 USAGE BIT OCCURS 3 TIMES.
           05  C PIC 1(2) USAGE BIT.
           05  D PIC 1 USAGE BIT OCCURS 2 TIMES.
       01  P TYPE T.
       PROCEDURE DIVISION USING P.
       MAIN-P.
           DISPLAY A OF P
           MOVE "XYZ" TO A OF P
           GOBACK.
       END PROGRAM ETYBPS.
       END PROGRAM ETYBP.
