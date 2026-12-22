      *>--- conformance-case
      *> id: pb7865-set-capacity-up-by-index-data-item
      *> rules: [FMT-14.9.39.2, 2014-FMT-14.9.35.1,
      *>    2014-SR-13.18.38.2-32]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7865. SET data-name-2 UP BY, a CAPACITY register,
      *> takes integer-1 or arithmetic-expression-4 alone. An
      *> arithmetic expression is built from "an identifier referencing
      *> a numeric data item" and numeric literals (2002 8.8.1, 2014
      *> 8.8.1, 2023 8.8.1.1), and an index-name or an index data item
      *> is neither. The control is
      *> pb7865_set_amounts_through_integer_items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7865F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS DYNAMIC CAPACITY IN CAP FROM 2 TO 9
             INDEXED BY IX.
       01 IDX USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 4
           SET IDX TO IX
           SET CAP UP BY IDX
           STOP RUN.
