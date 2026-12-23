      *>--- conformance-case
      *> id: w85_1989-AR-A_2_38_3-1
      *> rules: [1989-AR-A.2.38.3-1, 1989-AR-A.2.22.3-1,
      *>    1989-AR-A.2.44.3-1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> Rows 1989-AR-A.2.38.3-1 (REVERSE), 1989-AR-A.2.22.3-1
      *>   (LOWER-CASE) and 1989-AR-A.2.44.3-1 (UPPER-CASE),
      *>   each of which states "Argument-1 must be class
      *>   alphabetic or alphanumeric and must be at least one
      *>   character in length." (§1989:A.2.38.3 AR1,
      *>   §1989:A.2.22.3 AR1, §1989:A.2.44.3 AR1): the legal
      *>   forms. The arguments are an alphabetic item (AL),
      *>   an alphanumeric item (AX) and a one-character
      *>   literal, the shortest legal length.
      *> Derivation. REVERSE returns the characters of the
      *>   argument in reverse order, of the same length
      *>   (§1989:A.2.38.4 RV1: "the character in position j
      *>   of the returned value is the character from
      *>   position n-j+1 of argument-1"): AbC gives CbA, aB1d
      *>   gives d1Ba, Z gives Z. UPPER-CASE replaces each
      *>   lowercase letter by the corresponding uppercase
      *>   letter and keeps the length: AbC gives ABC, aB1d
      *>   gives AB1D, q gives Q. LOWER-CASE replaces each
      *>   uppercase letter by the corresponding lowercase
      *>   letter: AbC gives abc, aB1d gives ab1d, Q gives q.
      *>   The digit 1 is no letter and stays. The brackets
      *>   show the lengths.
      *> How it can fail: a compiler that refuses an
      *>   alphabetic or one-character argument, changes the
      *>   length or the digit, or reverses wrongly.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85CASEFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AL     PIC A(3) VALUE "AbC".
       01  AX     PIC X(4) VALUE "aB1d".
       01  O1     PIC X.
       01  O3     PIC X(3).
       01  O4     PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION REVERSE (AL) TO O3.
           DISPLAY "R1=[" O3 "]".
           MOVE FUNCTION REVERSE (AX) TO O4.
           DISPLAY "R2=[" O4 "]".
           MOVE FUNCTION REVERSE ("Z") TO O1.
           DISPLAY "R3=[" O1 "]".
           MOVE FUNCTION UPPER-CASE (AL) TO O3.
           DISPLAY "U1=[" O3 "]".
           MOVE FUNCTION UPPER-CASE (AX) TO O4.
           DISPLAY "U2=[" O4 "]".
           MOVE FUNCTION UPPER-CASE ("q") TO O1.
           DISPLAY "U3=[" O1 "]".
           MOVE FUNCTION LOWER-CASE (AL) TO O3.
           DISPLAY "L1=[" O3 "]".
           MOVE FUNCTION LOWER-CASE (AX) TO O4.
           DISPLAY "L2=[" O4 "]".
           MOVE FUNCTION LOWER-CASE ("Q") TO O1.
           DISPLAY "L3=[" O1 "]".
           STOP RUN.
