      *>--- conformance-case
      *> id: groups_of_zero_length_are_equal
      *> rules: [GR-8.8.4.2.7-1, 2002-GR-8.8.4.1.1.6.1-1,
      *>    2014-GR-8.8.4.1.1.6.1-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.7 GR1 (§2002:8.8.4.1.1.6.1 and
      *> §2014:8.8.4.1.1.6.1): "Two zero-length operands are equal."
      *> The groups hold the tables of N occurrences. With N 3 they
      *> hold ABC and ABD, so the first is less than the second. With N
      *> 0 each has the length zero, and they are equal: a comparison
      *> of the whole areas still finds the first one less.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8ZLEN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS ASC.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       01  G1.
           05  T1 PIC X OCCURS 0 TO 3 DEPENDING ON N.
       01  G2.
           05  T2 PIC X OCCURS 0 TO 3 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO G1
           MOVE "ABD" TO G2
           PERFORM COMPARE-P
           MOVE 0 TO N
           PERFORM COMPARE-P
           STOP RUN.
       COMPARE-P.
           IF G1 = G2 DISPLAY "EQUAL" ELSE DISPLAY "UNEQUAL" END-IF
           IF G1 < G2 DISPLAY "LESS" ELSE DISPLAY "NOT LESS" END-IF.
