      *>--- conformance-case
      *> id: 2014-GR-14_6_8_3-2
      *> rules: [2014-GR-14.6.8.3-2, 2014-GR-14.6.8.3-1]
      *> accept: [2014]
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> §2014:14.6.8.3, a floating-point numeric-edited receiver of a
      *> MOVE. GR1: "If the algebraic value of the sending operand is
      *> not zero, the exponent and significand of the value are
      *> adjusted such that the most significant digit of the
      *> significand is not zero." GR2: "Alignment and zero fill or
      *> truncation take place as described in the general rules and
      *> editing rules in 13.18.40, PICTURE clause", here the insertion
      *> of B, /, comma and 0 in the significand.
      *> A  12345.678 is 1234.5678 times ten to the 1: the significand
      *>    has 4 digits and no decimal point, 1234, exponent 01.
      *> B  1.2345 has its first digit before the point, exponent 00.
      *> C  -123.456 has its 3 digits before the point, exponent 00,
      *>    and 2 after it, 45; the 6 is truncated. C has the picture
      *>    of a type.
      *> D  0.00123456 is 123.456 times ten to the -5; D is the SAME AS
      *>    C. Then 1.5 times ten to the 20 is 150.00 times ten to the
      *>    18.
      *> A  a zero has a zero significand and a zero exponent.
      *> Fails if the leading zeros of a value stay in the significand,
      *> or if digits past its capacity change the exponent.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7S3FED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC +9B9/9,9E+99.
       01 B PIC +9.90999E+99.
       01 T1 TYPEDEF PIC +9(3).9B9E+99.
       01 C TYPE T1.
       01 D SAME AS C.
       01 S PIC S9(3)V9(3) VALUE -123.456.
       01 F USAGE FLOAT-LONG.
       PROCEDURE DIVISION.
       M1.
           MOVE 12345.678 TO A DISPLAY "[" A "]"
           MOVE 1.2345 TO B DISPLAY "[" B "]"
           MOVE S TO C DISPLAY "[" C "]"
           MOVE 0.00123456 TO D DISPLAY "[" D "]"
           MOVE 1.5E+20 TO F
           MOVE F TO D DISPLAY "[" D "]"
           MOVE 0 TO A DISPLAY "[" A "]"
           STOP RUN.
