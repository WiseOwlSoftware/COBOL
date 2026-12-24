      *>--- conformance-case
      *> id: pb7914_strong_group_dynamic_table
      *> rules: [GR-8.8.4.2.12-p2, GR-8.8.4.2.1-12]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> The program collating sequence is STANDARD-1, so the order of the
      *> characters is not the implementor's.
      *> kb/Work PB7914. Two groups of one strong type that hold an
      *> OCCURS DYNAMIC table, compared element by element.
      *> §2023:8.8.4.2.12 (§2014:8.8.4.1.1.9): "each elementary item
      *> of the first operand is compared with the corresponding
      *> elementary item of the second operand", in order, "until a
      *> pair of elementary items is unequal". §2023:14.6.9.3
      *> (§2014:8.5.1.6.3.5.2) for the table: "If the two tables do
      *> not have the same current capacity, comparison continues by
      *> comparing each successive remaining element of the larger
      *> table with spaces." So a capacity is never compared itself.
      *> Part 1, lines 1 to 9: a table of PIC X(2) between two items.
      *> 1: one equal element each. 2: G2 has a second element of
      *> spaces, equal to spaces. 3 and 4: the second element is "AA",
      *> greater than spaces. 5: the first elements differ, so the
      *> second is not asked. 6: the tables are equal again and Z,
      *> after them, decides. 7 and 8: both tables are empty, then
      *> only one is. 9: an element that sorts below spaces (X"01")
      *> makes the larger table the lesser operand.
      *> Part 2, lines 10 to 17: the element is a group that holds a
      *> numeric item, a dynamic-length item, a second dynamic table
      *> and a fixed table. 10: the inner tables differ in capacity by
      *> elements of spaces and of length zero only. 11 and 12: the
      *> inner table's second remaining element has "Z" in its
      *> dynamic-length item. 13: an item before the inner table
      *> decides first. 14: a remaining outer element of spaces whose
      *> numeric integer is zero: §2023:8.8.4.2.5 (§2014:8.8.4.1.1.4)
      *> compares its digits "00", which are greater than spaces. 15
      *> and 16: <= and >= of equal groups. 17: EVALUATE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7914A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ASCII-ORDER.
       SPECIAL-NAMES. ALPHABET ASCII-ORDER IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 N PIC 9.
          05 D PIC X(2) OCCURS DYNAMIC CAPACITY IN DC FROM 0 TO 3.
          05 Z PIC X.
       01 G1 TYPE T.
       01 G2 TYPE T.
       01 G3 TYPE T.
       01 G4 TYPE T.
       01 U TYPEDEF STRONG.
          05 E OCCURS DYNAMIC FROM 0 TO 5.
             10 X PIC X(2).
             10 M PIC 9(2).
             10 I OCCURS DYNAMIC FROM 0 TO 4.
                15 IX PIC X.
                15 IY PIC X DYNAMIC LENGTH.
             10 F PIC X OCCURS 2.
       01 H1 TYPE U.
       01 H2 TYPE U.
       PROCEDURE DIVISION.
           MOVE 1 TO N OF G1 N OF G2
           MOVE "M" TO Z OF G1 Z OF G2
           MOVE "AB" TO D OF G1 (1) D OF G2 (1)
           IF G1 = G2 DISPLAY "1 EQUAL" ELSE DISPLAY "1 NO".
           MOVE SPACES TO D OF G2 (2)
           IF G1 = G2 DISPLAY "2 EQUAL" ELSE DISPLAY "2 NO".
           MOVE "AA" TO D OF G2 (2)
           IF G1 < G2 DISPLAY "3 LESS" ELSE DISPLAY "3 NO".
           IF G2 > G1 DISPLAY "4 GREATER" ELSE DISPLAY "4 NO".
           MOVE "AC" TO D OF G1 (1)
           IF G1 > G2 DISPLAY "5 GREATER" ELSE DISPLAY "5 NO".
           MOVE "AB" TO D OF G1 (1)
           MOVE SPACES TO D OF G2 (2)
           MOVE "L" TO Z OF G2
           IF G1 > G2 DISPLAY "6 GREATER" ELSE DISPLAY "6 NO".

           MOVE 1 TO N OF G3 N OF G4
           MOVE "M" TO Z OF G3 Z OF G4
           IF G3 = G4 DISPLAY "7 EQUAL" ELSE DISPLAY "7 NO".
           MOVE "A" TO D OF G3 (1)
           IF G3 NOT = G4 DISPLAY "8 UNEQUAL" ELSE DISPLAY "8 NO".
           MOVE X"0120" TO D OF G3 (1)
           IF G3 < G4 DISPLAY "9 LESS" ELSE DISPLAY "9 NO".

           MOVE "AB" TO X OF H1 (1) X OF H2 (1)
           MOVE 1 TO M OF H1 (1) M OF H2 (1)
           MOVE "P" TO F OF H1 (1 1) F OF H2 (1 1)
           MOVE "Q" TO F OF H1 (1 2) F OF H2 (1 2)
           MOVE "K" TO IX OF H1 (1 1) IX OF H2 (1 1)
           MOVE SPACE TO IX OF H2 (1 2) IX OF H2 (1 3)
           MOVE "" TO IY OF H2 (1 2) IY OF H2 (1 3)
           IF H1 = H2 DISPLAY "10 EQUAL" ELSE DISPLAY "10 NO".
           MOVE "Z" TO IY OF H2 (1 3)
           IF H1 < H2 DISPLAY "11 LESS" ELSE DISPLAY "11 NO".
           IF H2 > H1 DISPLAY "12 GREATER" ELSE DISPLAY "12 NO".
           MOVE 2 TO M OF H1 (1)
           IF H1 > H2 DISPLAY "13 GREATER" ELSE DISPLAY "13 NO".
           MOVE H2 TO H1
           MOVE SPACES TO X OF H1 (2) F OF H1 (2 1) F OF H1 (2 2)
           MOVE 0 TO M OF H1 (2)
           IF H1 > H2 DISPLAY "14 GREATER" ELSE DISPLAY "14 NO".
           MOVE H2 TO H1
           IF H1 <= H2 DISPLAY "15 NOT GREATER" ELSE DISPLAY "15 NO".
           IF H1 >= H2 DISPLAY "16 NOT LESS" ELSE DISPLAY "16 NO".
           EVALUATE H1
              WHEN H2 DISPLAY "17 EQUAL"
              WHEN OTHER DISPLAY "17 NO"
           END-EVALUATE
           STOP RUN.
