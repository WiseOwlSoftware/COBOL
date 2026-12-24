      *>--- conformance-case
      *> id: strong_groups_of_equivalent_types
      *> rules: [GR-8.8.4.2.12-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The program collating sequence is STANDARD-1, so the order of the
      *> characters is not the implementor's.
      *> 8.8.4.2.12 with 8.5.3.1: two strongly-typed groups may be
      *> compared when they are of one type, and the type declarations
      *> of two source elements are one type when they are equivalent.
      *> The names of the subordinate items differ here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRONGEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ASCII-ORDER.
       SPECIAL-NAMES. ALPHABET ASCII-ORDER IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG GLOBAL.
          05 TA PIC 9(3).
          05 TB PIC X(2).
       01 G TYPE T GLOBAL.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 7 TO TA OF G.
           MOVE "AB" TO TB OF G.
           CALL "INNER".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 UA PIC 9(3).
          05 UB PIC X(2).
       01 H TYPE T.
       PROCEDURE DIVISION.
       MAIN-I.
           MOVE 7 TO UA OF H.
           MOVE "AB" TO UB OF H.
           IF G = H DISPLAY "SAME=EQ"
           ELSE DISPLAY "SAME=NE" END-IF.
           MOVE "AC" TO UB OF H.
           IF G < H DISPLAY "SAME=LT"
           ELSE DISPLAY "SAME=GE" END-IF.
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM STRONGEQ.
