      *>--- conformance-case
      *> id: pb7865-set-size-to-index-name
      *> rules: [FMT-14.9.39.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7865. SET SIZE OF data-name-3 TO, a dynamic-length
      *> elementary item, takes integer-2 or arithmetic-expression-5
      *> alone. An arithmetic expression is built from "an identifier
      *> referencing a numeric data item" and numeric literals (2002
      *> 8.8.1, 2014 8.8.1, 2023 8.8.1.1), and an index-name or an
      *> index data item is neither.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7865G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABCDE".
          05 E PIC X OCCURS 5 INDEXED BY IX IY.
       01 IDX USAGE INDEX.
       01 D PIC X DYNAMIC LENGTH LIMIT IS 9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 4
           SET SIZE OF D TO IX
           STOP RUN.
