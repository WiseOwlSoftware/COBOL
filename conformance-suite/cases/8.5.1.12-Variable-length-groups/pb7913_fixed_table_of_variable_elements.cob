      *>--- conformance-case
      *> id: pb7913_fixed_table_of_variable_elements
      *> rules: [GR-8.5.1.12.2-p2,
      *>    GR-14.6.9.2-1,
      *>    GR-14.6.9.2-2]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7913. A table with a fixed number of occurrences, or
      *> an OCCURS DEPENDING one, opposite an OCCURS DYNAMIC table when
      *> the elements hold a dynamic-length item. §2023:8.5.1.12.2
      *> (§2014:8.5.1.9.1): "Two tables correspond if at least one of
      *> them is a dynamic-capacity table and they occupy the same
      *> relative byte positions within their groups." §2023:8.5.1.12.3
      *> (§2014:8.5.1.9.2): the one that is not dynamic "is treated as
      *> though it were a dynamic-capacity table whose capacity is
      *> either its fixed number of occurrences or the value of the
      *> DEPENDING operand". The elements here are one byte and one
      *> dynamic-length item each, so they match and each MOVE and
      *> comparison is legal.
      *> §2023:14.6.9.2 (§2014:8.5.1.6.3.5.1):
      *>  1  two elements arrive, and the item after the table moves
      *>     too
      *>  2  the groups are then equal
      *>  3  the first elements differ
      *>  4  the receiving table has two elements: the third is not
      *>     moved
      *>  5  §2023:14.6.9.3 (§2014:8.5.1.6.3.5.2): the remaining
      *>     element of the larger table is compared with spaces, "c"
      *>     is greater
      *>  6  that element is spaces: equal
      *>  7  a sender of one element: the receiving table's second
      *>     element is space filled, a dynamic-length item to length
      *>     zero (§2023:14.9.25.4 GR9b, §2014:14.9.24.3 GR9b)
      *>  8  and then equal
      *>  9  an OCCURS DEPENDING sender gives N5 = 2 elements
      *> 11  N5 = 3: the third element against spaces
      *> 12  an OCCURS DEPENDING receiver of three elements: the third
      *>     filled
      *> 13  of one element: the second keeps its content
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7913A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G3.
          05 T3 OCCURS 2.
             10 F3 PIC X.
             10 D3 PIC X DYNAMIC LENGTH.
          05 Z3 PIC XX VALUE "zz".
       01 G4.
          05 T4 OCCURS DYNAMIC CAPACITY IN C4.
             10 F4 PIC X.
             10 D4 PIC X DYNAMIC LENGTH.
          05 Z4 PIC XX VALUE "yy".
       01 N5 PIC 9 VALUE 2.
       01 G5.
          05 T5 OCCURS 1 TO 4 DEPENDING ON N5.
             10 F5 PIC X.
             10 D5 PIC X DYNAMIC LENGTH.
       01 G6.
          05 T6 OCCURS DYNAMIC CAPACITY IN C6.
             10 F6 PIC X.
             10 D6 PIC X DYNAMIC LENGTH.
       01 I PIC 9.
       PROCEDURE DIVISION.
           MOVE "a" TO F3(1)
           MOVE "b" TO F3(2)
           MOVE "first" TO D3(1)
           MOVE "2nd" TO D3(2)
      *> fixed to dynamic
           MOVE G3 TO G4
           DISPLAY "1 " C4 " " F4(1) "[" D4(1) "]" F4(2) "[" D4(2) "]"
             Z4
           IF G3 = G4 DISPLAY "2 EQUAL" ELSE DISPLAY "2 NOT" END-IF
      *> dynamic, 3 elements, to fixed: the third is not moved
           MOVE "c" TO F4(3)
           MOVE "third" TO D4(3)
           MOVE "x" TO D4(1)
           IF G3 = G4 DISPLAY "3 EQUAL" ELSE DISPLAY "3 NOT" END-IF
           MOVE G4 TO G3
           DISPLAY "4 " F3(1) "[" D3(1) "]" F3(2) "[" D3(2) "]" Z3
           IF G3 < G4 DISPLAY "5 LESS" ELSE DISPLAY "5 NOT" END-IF
           MOVE SPACE TO F4(3)
           MOVE "  " TO D4(3)
           IF G3 = G4 DISPLAY "6 EQUAL" ELSE DISPLAY "6 NOT" END-IF
      *> dynamic, 1 element, to fixed: the second is space filled
           SET C4 TO 1
           MOVE G4 TO G3
           DISPLAY "7 " F3(1) "[" D3(1) "]" F3(2) "[" D3(2) "]" Z3
           IF G3 = G4 DISPLAY "8 EQUAL" ELSE DISPLAY "8 NOT" END-IF
      *> occurs depending sender: DEPENDING value elements
           MOVE "p" TO F5(1)
           MOVE "q" TO F5(2)
           MOVE "pp" TO D5(1)
           MOVE "qqq" TO D5(2)
           MOVE G5 TO G6
           DISPLAY "9 " C6 " " F6(1) "[" D6(1) "]" F6(2) "[" D6(2) "]"
           IF G5 = G6 DISPLAY "10 EQUAL" ELSE DISPLAY "10 NOT" END-IF
      *> occurs depending receiver, N5 = 3
           MOVE 3 TO N5
           MOVE "r" TO F5(3)
           MOVE "rrr" TO D5(3)
           IF G5 > G6 DISPLAY "11 GREATER" ELSE DISPLAY "11 NOT" END-IF
           MOVE "s" TO F6(1)
           MOVE G6 TO G5
           DISPLAY "12 " F5(1) "[" D5(1) "]" F5(2) "[" D5(2) "]"
             F5(3) "[" D5(3) "]"
           MOVE 1 TO N5
           MOVE "u" TO F6(1)
           MOVE G6 TO G5
           MOVE 2 TO N5
           DISPLAY "13 " F5(1) "[" D5(1) "]" F5(2) "[" D5(2) "]"
           STOP RUN.
