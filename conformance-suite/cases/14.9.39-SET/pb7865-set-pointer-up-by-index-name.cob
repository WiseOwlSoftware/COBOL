      *>--- conformance-case
      *> id: pb7865-set-pointer-up-by-index-name
      *> rules: [FMT-14.9.39.2, 2014-FMT-14.9.35.1, 2002-FMT-14.8.35.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7865. SET UP BY of a data-pointer takes an
      *> arithmetic expression alone (arithmetic-expression-3). An
      *> arithmetic expression is built from "an identifier referencing
      *> a numeric data item" and numeric literals (2002 8.8.1, 2014
      *> 8.8.1, 2023 8.8.1.1), and an index-name or an index data item
      *> is neither.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7865D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABCDE".
          05 E PIC X OCCURS 5 INDEXED BY IX IY.
       01 IDX USAGE INDEX.
       01 P USAGE POINTER.
       01 B PIC X(9).
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1
           SET P TO ADDRESS OF B
           SET P UP BY IX
           STOP RUN.
