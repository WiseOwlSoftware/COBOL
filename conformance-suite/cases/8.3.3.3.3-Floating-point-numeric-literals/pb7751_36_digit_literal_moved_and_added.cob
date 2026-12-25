      *>--- conformance-case
      *> id: pb7751_36_digit_literal_moved_and_added
      *> rules: [SR-8.3.3.3.3-2, GR-8.3.3.3.3-5,
      *>     GR-14.6.8.2-4, GR-14.6.8.4-2, GR-14.9.2.4-4,
      *>     GR-14.9.44.4-4, DOC-A.1-82,
      *>     2014-GR-8.3.1.2.2.2-5, 2014-GR-14.9.2.3-4, 2014-GR-14.6.8.1-4,
      *>    2014-GR-14.9.40.3-4, 2014-SR-8.3.1.2.2.2-2, GR-14.6.8.2-3,
      *>    2014-GR-14.6.8.1-3]
      *> accept: {from: 2014}
      *> requires: [A.3-1]
      *> source-format: fixed
      *>---
      *> kb/Work PB7751 - a floating-point literal's significand is
      *> 1 to 36 digits (8.3.3.3.3 SR2; 2014: 8.3.1.2.2.2) and its
      *> value "the algebraic product of the value of its
      *> significand and the quantity derived by raising ten to the
      *> power of the exponent" (GR5). No rule rounds it to the 34
      *> digits of a standard-decimal intermediate data item here:
      *>   MOVE: "transferred to the receiving digits with zero
      *>     fill or truncation on either end as required" (14.6.8.2
      *>     GR4); a floating-point edited receiver keeps the 36
      *>     digits its PICTURE has.
      *>   ADD and SUBTRACT, native arithmetic, no operand with a
      *>     native usage: "enough places shall be carried so as not
      *>     to lose any significant digits during execution"
      *>     (14.9.2.4 GR4; 14.9.44.4 GR4).
      *> The literal of 36 nines is below 2 and each leg truncates
      *> it to nines; one rounded to 34 digits is 2. MOVEP:
      *> 1999999999999.99... keeps the digit of ten to the tenth, 9;
      *> rounded it is 2000000000000 and keeps 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7751M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC 9.9(30).
       01 E36 PIC +9.9(35)E+9999.
       01 W PIC 9V9(30) VALUE 0.
       01 QE PIC Z(14)9.9(16).
       01 I PIC 9(5).
       01 IE PIC Z(4)9.
       01 PS PIC 9P(10).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1.99999999999999999999999999999999999E+0 TO W
           MOVE W TO F
           DISPLAY "MOVE    " F
           MOVE 12345.9999999999999999999999999999999E+0 TO I
           MOVE I TO IE
           DISPLAY "MOVEI   " IE
           MOVE 1.99999999999999999999999999999999999E-1 TO F
           DISPLAY "MOVE-1  " F
           MOVE 1.99999999999999999999999999999999999E-10 TO F
           DISPLAY "MOVE-10 " F
           MOVE 1.99999999999999999999999999999999999E+12 TO PS
           MOVE PS TO QE
           DISPLAY "MOVEP   " QE
           MOVE 1.23456789012345678901234567890123456E+0 TO E36
           DISPLAY "MOVEE   " E36
           MOVE -1.23456789012345678901234567890123456E-90 TO E36
           DISPLAY "MOVEE-90 " E36
           INITIALIZE W REPLACING NUMERIC DATA BY
             1.99999999999999999999999999999999999E+0
           MOVE W TO F
           DISPLAY "INIT    " F
           MOVE 0 TO W
           ADD 1.99999999999999999999999999999999999E+0 TO W
           MOVE W TO F
           DISPLAY "ADD     " F
           MOVE 3 TO W
           SUBTRACT 1.00000000000000000000000000000000001E+0 FROM W
           MOVE W TO F
           DISPLAY "SUB     " F
           STOP RUN.
