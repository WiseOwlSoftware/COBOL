      *>--- conformance-case
      *> id: figurative_constant_under_a_unary_boolean_operator
      *> rules: [2002-GR-8.3.1.2.5.3-2, 2014-GR-8.3.1.2.5.3-2,
      *>    GR-8.3.3.6.4-3, 2002-GR-8.8.2-8, 2014-GR-8.8.2-8,
      *>    GR-8.8.2-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.6.4 GR2, NOTE 1: a figurative constant takes the
      *> size of a data item or literal when it "is moved to it,
      *> compared with it, or paired with it in a binary operation".
      *> The operand of B-NOT is none of these. §2023:8.8.2 GR10 takes
      *> the length of the result from the operand, and its NOTE 2 (the
      *> NOTE of GR7 in 2014 and 2002) says "Lengths are established
      *> for each boolean operation, including unary operations, in the
      *> order in which the operations are evaluated". So the length is
      *> not stated, and GR3 b) and c) give it (§2014:8.3.1.2.5.3 GR2 c
      *> and d, §2002:8.3.1.2.5.3 GR2 c and d): one position for ZERO,
      *> those of literal-1 for ALL literal-1. B-NOT ZERO is 1, and
      *> B-NOT ALL B"10" is 01; as intermediate results they are
      *> extended with boolean zeros beside a longer operand.
      *> Line 1: 1 is stored in six positions as 100000.
      *> Line 2: 01 is stored as 010000, also with parentheses.
      *> Line 3: 1 is compared with 100000 as 100000: equal.
      *> Line 4: 1 is compared with 111111 as 100000: not equal.
      *> Line 5: 01 is compared with 010101 as 010000: not equal.
      *> Line 6: a selection object, as line 3.
      *> Line 7: 111111 B-AND 1 is 100000.
      *> Line 8: 000000 B-OR 01 is 010000.
      *> Line 9: neither ZERO nor ALL B"01" has a size from the other,
      *> so 0 is extended to 00; 00 B-OR 01 is 01 in both orders, stored
      *> as 010000.
      *> A constant repeated to the size of the receiver or of the other
      *> operand gives 111111, 010101 and other lines throughout.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7CFIGUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ONES PIC 1(6) VALUE B"111111".
       01 ZEROS6 PIC 1(6) VALUE B"000000".
       01 FIRST1 PIC 1(6) VALUE B"100000".
       01 ALTER1 PIC 1(6) VALUE B"010101".
       01 R PIC 1(6).
       01 S PIC 1(6).
       01 X PIC X(6).
       01 Y PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = B-NOT ZERO
           MOVE R TO X
           DISPLAY "1 " X
           COMPUTE R = B-NOT ALL B"10"
           COMPUTE S = B-NOT (ALL B"10")
           MOVE R TO X
           MOVE S TO Y
           DISPLAY "2 " X " " Y
           IF FIRST1 = B-NOT ZERO
               DISPLAY "3 EQUAL"
           ELSE
               DISPLAY "3 NOT EQUAL"
           END-IF
           IF B-NOT ZERO = ONES
               DISPLAY "4 EQUAL"
           ELSE
               DISPLAY "4 NOT EQUAL"
           END-IF
           IF ALTER1 = B-NOT ALL B"10"
               DISPLAY "5 EQUAL"
           ELSE
               DISPLAY "5 NOT EQUAL"
           END-IF
           EVALUATE FIRST1
               WHEN B-NOT ZERO
                   DISPLAY "6 SELECTED"
               WHEN OTHER
                   DISPLAY "6 OTHER"
           END-EVALUATE
           COMPUTE R = ONES B-AND B-NOT ZERO
           MOVE R TO X
           DISPLAY "7 " X
           COMPUTE R = ZEROS6 B-OR B-NOT ALL B"10"
           MOVE R TO X
           DISPLAY "8 " X
           COMPUTE R = ZERO B-OR ALL B"01"
           COMPUTE S = ALL B"01" B-OR ZERO
           MOVE R TO X
           MOVE S TO Y
           DISPLAY "9 " X " " Y
           STOP RUN.
