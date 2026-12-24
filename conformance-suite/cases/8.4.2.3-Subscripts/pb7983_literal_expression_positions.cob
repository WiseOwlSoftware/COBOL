      *>--- conformance-case
      *> id: pb7983_literal_expression_positions
      *> rules: [GR-8.4.2.3.4-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7983. An arithmetic expression of literals whose
      *> value is an integer is a position wherever a subscript or a
      *> reference modifier is written, in the report section too,
      *> where no statement holds it: 4 / 2 is 2, 2.5 * 2 is 5, 6 / 2
      *> is 3, 2.5 + 0.5 is 3, - 3 * -1 is 3 and 12 / 2 is 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7983J.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB7983J.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT G ASSIGN TO "PB7983J.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F REPORT R1.
       FD G.
       01 G-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01 K2 CONSTANT AS 2.5.
       01 TT VALUE "ABCDEF".
          05 T PIC X OCCURS 6.
       REPORT SECTION.
       RD R1.
       01 D1 TYPE DE LINE PLUS 1.
          05 COLUMN 1 PIC X SOURCE T (4 / 2).
          05 COLUMN 3 PIC X SOURCE T (K2 * 2).
          05 COLUMN 5 PIC X(2) SOURCE TT (6 / 2:4 / 2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY T (4 / 2) T (K2 + 0.5) T (- 3 * -1).
           DISPLAY TT (6 / 2:4 / 2).
           MOVE "Z" TO T (12 / 2).
           DISPLAY TT.
           STOP RUN.
       END PROGRAM PB7983J.
