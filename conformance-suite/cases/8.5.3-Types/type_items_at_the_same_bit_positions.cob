      *>--- conformance-case
      *> id: type_items_at_the_same_bit_positions
      *> rules: [GR-8.5.3.1-p6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.1: two type declarations are equivalent when,
      *> among others, each elementary item has a corresponding one
      *> "starting at the same relative byte or bit position". The bit
      *> items of the two T share one byte and start at the same bits,
      *> so the CALL is legal and the called program takes and stores
      *> the item A of the argument. The control of
      *> type-item-bit-position-differs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETYBQ.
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
           CALL "ETYBQS" AS NESTED USING X
           DISPLAY A OF X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETYBQS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  T TYPEDEF STRONG.
           05  A PIC X(3).
           05  B PIC 1 USAGE BIT OCCURS 2 TIMES.
           05  C PIC 1(2) USAGE BIT.
           05  D PIC 1 USAGE BIT OCCURS 3 TIMES.
       01  P TYPE T.
       PROCEDURE DIVISION USING P.
       MAIN-P.
           DISPLAY A OF P
           MOVE "XYZ" TO A OF P
           GOBACK.
       END PROGRAM ETYBQS.
       END PROGRAM ETYBQ.
