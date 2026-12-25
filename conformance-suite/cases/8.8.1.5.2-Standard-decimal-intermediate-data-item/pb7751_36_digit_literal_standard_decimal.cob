      *>--- conformance-case
      *> id: pb7751_36_digit_literal_standard_decimal
      *> rules: [GR-8.8.1.5.2-1, GR-14.6.8.2-4,
      *>     GR-11.9.11.2-3, 2014-GR-8.8.1.5.1-1, 2014-GR-14.6.8.1-4]
      *> accept: {from: 2014}
      *> requires: [A.3-1, A.3-3]
      *> source-format: fixed
      *>---
      *> kb/Work PB7751 - under ARITHMETIC IS STANDARD-DECIMAL "any
      *> operand of an arithmetic expression that is not already in
      *> SDIDI form is converted into this form. If the operand value
      *> cannot be expressed exactly in an SDIDI, the value is
      *> rounded" (8.8.1.5.2 GR1; 2014: 8.8.1.5.1 item 1), to 34
      *> digits, NEAREST-AWAY-FROM-ZERO by default. So a literal of
      *> 36 nines is 2 in an arithmetic statement, alone or beside an
      *> operator, and in a relation, whose operands are converted
      *> too (8.8.4.2.4; 2014: 8.8.4.1.1.3).
      *> A MOVE has no arithmetic expression: every digit is
      *> transferred (14.6.8.2 GR4), and the literal stays below 2.
      *>   MUL3: 1.0000000000000000000000000000000005 has 35 digits; it
      *>     is converted to 1.000000000000000000000000000000001 and
      *>     the product is 3.000000000000000000000000000000003, where
      *>     the exact product is 3.0000000000000000000000000000000015.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7751D.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC 9.9(30).
       01 E36 PIC +9.9(35)E+9999.
       01 W PIC 9V9(30) VALUE 0.
       01 T2 PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1.99999999999999999999999999999999999E+0 TO W
           MOVE W TO F
           DISPLAY "ADD     " F
           COMPUTE W = 1.99999999999999999999999999999999999E+0
           MOVE W TO F
           DISPLAY "COMPUTE " F
           COMPUTE E36 =
             1.0000000000000000000000000000000005E+0 * 3
           DISPLAY "MUL3    " E36
           IF 1.99999999999999999999999999999999999E+0 = T2
             DISPLAY "REL     EQUAL"
           ELSE
             DISPLAY "REL     NOT EQUAL"
           END-IF
           MOVE 1.99999999999999999999999999999999999E+0 TO W
           MOVE W TO F
           DISPLAY "MOVE    " F
           MOVE 1.99999999999999999999999999999999999E-10 TO F
           DISPLAY "MOVE-10 " F
           MOVE 1.23456789012345678901234567890123456E+0 TO E36
           DISPLAY "MOVEE   " E36
           MOVE 1.23456789012345678901234567890123456E-90 TO E36
           DISPLAY "MOVEE-90 " E36
           STOP RUN.
