      *>--- conformance-case
      *> id: pb7865-set-index-to-index-expression
      *> rules: [FMT-14.9.39.2, 2014-FMT-14.9.35.1, 2002-FMT-14.8.35.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7865. The sender of SET index-name-1 TO is
      *> arithmetic-expression-1, index-name-2 or identifier-2. IY
      *> alone is index-name-2; IY + 1 is an arithmetic expression. An
      *> arithmetic expression is built from "an identifier referencing
      *> a numeric data item" and numeric literals (2002 8.8.1, 2014
      *> 8.8.1, 2023 8.8.1.1), and an index-name or an index data item
      *> is neither. The control is
      *> pb7865_set_amounts_through_integer_items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7865C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABCDE".
          05 E PIC X OCCURS 5 INDEXED BY IX IY.
       01 IDX USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IY TO 2
           SET IX TO IY + 1
           STOP RUN.
