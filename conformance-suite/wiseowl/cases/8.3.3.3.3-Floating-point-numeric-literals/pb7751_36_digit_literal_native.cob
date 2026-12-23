      *>--- conformance-case
      *> id: pb7751_36_digit_literal_native
      *> rules: [GR-8.3.3.3.3-5, DOC-A.1-82, DOC-A.1-123,
      *>     GR-11.9.11.2-1, 2014-GR-8.3.1.2.2.2-5]
      *> accept: {from: 2014}
      *> requires: [A.3-1]
      *> source-format: fixed
      *>---
      *> kb/Work PB7751 - the method of native arithmetic and its
      *> intermediate rounding are the implementor's (8.8.1.3,
      *> 11.9.11.2 GR1): docs/conformance DOC-A.1-82 determines that a
      *> floating-point literal is held as the fixed-point value it
      *> writes, every digit of a 36-digit significand kept, so its
      *> notation changes nothing and INTERMEDIATE ROUNDING, here
      *> PROHIBITED, does not reach it. A literal rounded to 34
      *> digits is 2 in every leg that shows nines, equal to T2, or
      *> the size error.
      *>   PROD: (10**18 - 1) * (10**18 - 2) =
      *>     999999999999999997000000000000000002, 36 digits.
      *>   LANE: that product plus 0.0E+0 is the product.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7751N.
       OPTIONS.
           INTERMEDIATE ROUNDING IS PROHIBITED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC 9.9(30).
       01 E36 PIC +9.9(35)E+9999.
       01 W PIC 9V9(30) VALUE 0.
       01 I PIC 9(5).
       01 IE PIC Z(4)9.
       01 T2 PIC 9 VALUE 2.
       01 A18 PIC 9(18) VALUE 999999999999999999.
       01 B18 PIC 9(18) VALUE 999999999999999998.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO W
           MULTIPLY 1.99999999999999999999999999999999999E+0 BY W
           MOVE W TO F
           DISPLAY "MULT    " F
           DIVIDE 1.99999999999999999999999999999999999E+0 BY 1 GIVING W
           MOVE W TO F
           DISPLAY "DIVIDE  " F
           COMPUTE W = 1.99999999999999999999999999999999999E+0
             ON SIZE ERROR DISPLAY "SIZE ERROR"
           END-COMPUTE
           MOVE W TO F
           DISPLAY "COMPUTE " F
           COMPUTE E36 = 1.23456789012345678901234567890123456E+0
           DISPLAY "COMPE   " E36
           COMPUTE E36 = 0 + 1.23456789012345678901234567890123456E-90
           DISPLAY "COMPE-90 " E36
           COMPUTE E36 = A18 * B18
           DISPLAY "PROD    " E36
           IF A18 * B18 + 0.0E+0 = A18 * B18
             DISPLAY "LANE    EQUAL"
           ELSE
             DISPLAY "LANE    NOT EQUAL"
           END-IF
           IF 1.99999999999999999999999999999999999E+0 < T2
             DISPLAY "REL     LESS"
           ELSE
             DISPLAY "REL     NOT LESS"
           END-IF
           EVALUATE T2
             WHEN 1.99999999999999999999999999999999999E+0
               DISPLAY "EVAL    EQUAL"
             WHEN OTHER
               DISPLAY "EVAL    NOT EQUAL"
           END-EVALUATE
           COMPUTE I = FUNCTION INTEGER
             (1.99999999999999999999999999999999999E+0)
           MOVE I TO IE
           DISPLAY "INTEGER " IE
           COMPUTE I = FUNCTION INTEGER-PART
             (1.99999999999999999999999999999999999E+0)
           MOVE I TO IE
           DISPLAY "INTPART " IE
           STOP RUN.
