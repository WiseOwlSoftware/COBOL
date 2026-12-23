      *>--- conformance-case
      *> id: pb7865-set-index-down-by-index-data-item
      *> rules: [FMT-14.9.39.2, 2014-FMT-14.9.35.1, 2002-FMT-14.8.35.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7865. SET index-name-3 DOWN BY takes
      *> arithmetic-expression-2 alone. An arithmetic expression is
      *> built from "an identifier referencing a numeric data item" and
      *> numeric literals (2002 8.8.1, 2014 8.8.1, 2023 8.8.1.1), and
      *> an index-name or an index data item is neither. The control is
      *> pb7865_set_amounts_through_integer_items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7865B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABCDE".
          05 E PIC X OCCURS 5 INDEXED BY IX IY.
       01 IDX USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 3
           SET IDX TO IX
           SET IX DOWN BY IDX
           STOP RUN.
