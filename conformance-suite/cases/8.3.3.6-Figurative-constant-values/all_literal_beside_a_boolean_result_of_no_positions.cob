      *>--- conformance-case
      *> id: all_literal_beside_a_boolean_result_of_no_positions
      *> rules: [2014-GR-8.3.1.2.5.3-2, GR-8.3.3.6.4-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.6.4 GR2 (§2014:8.3.1.2.5.3 GR2): the string of the
      *> constant is truncated "until the number of character positions
      *> remaining is equal either to 1 or to the number of character
      *> positions in the associated data item, literal, or intermediate
      *> result, whichever is greater".
      *> G is a bit group of NG = 0 positions, so G B-OR G has none
      *> (§2023:8.8.2 GR9, §2014:8.8.2 GR7) and the constant beside it
      *> has one. Line 1: G B-OR G is extended with a boolean zero
      *> (§2023:8.8.4.2.8 rule 2, §2014:8.8.4.1.1.7 rule 2), and 0 is
      *> not 1. Line 2: 0 is 0. Line 3: G is extended to the one position
      *> of ALL B"10", which is 1; 0 B-OR 1 is 1, stored in R as 1000. A
      *> constant of no positions gives EQUAL and 0000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7CALLZL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG PIC 9 VALUE 0.
       01 G GROUP-USAGE BIT.
          05 GT PIC 1 OCCURS 0 TO 4 DEPENDING ON NG.
       01 R PIC 1(4) VALUE B"0110".
       01 X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           IF G B-OR G = ALL B"1"
               DISPLAY "1 EQUAL"
           ELSE
               DISPLAY "1 NOT EQUAL"
           END-IF
           IF G B-OR G = ALL B"0"
               DISPLAY "2 EQUAL"
           ELSE
               DISPLAY "2 NOT EQUAL"
           END-IF
           COMPUTE R = G B-OR ALL B"10"
           MOVE R TO X
           DISPLAY "3 " X
           STOP RUN.
