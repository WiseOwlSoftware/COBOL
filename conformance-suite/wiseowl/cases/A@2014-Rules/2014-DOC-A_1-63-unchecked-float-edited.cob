      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-float-edited
      *> rules: [2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2014}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-DATA-OVERFLOW and EC-SIZE-TRUNCATION, a floating-point
      *>   numeric-edited receiver (D-FLOAT-EDITED-RECEIVER). A finite
      *>   value past the picture and an infinity give the same image:
      *>   every digit of the significand is 9, the exponent is the
      *>   largest, the sign is the value's.
      *> A NaN gives the image of zero, and BLANK WHEN ZERO applies.
      *> An inexact result under ROUNDED MODE IS PROHIBITED leaves the
      *>   receiver, edited or not (§2014:14.7.3.2 rule 7). A result too
      *>   far from zero is no matter of rounding and is stored as with
      *>   any other mode.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63A7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D FLOAT-LONG VALUE 1.0E+200.
       01 I FLOAT-LONG.
       01 M FLOAT-BINARY-64.
       01 Q FLOAT-LONG.
       01 A PIC +9.99E+99.
       01 B PIC -9.9(3)E+9999.
       01 C PIC 9.9E+9.
       01 Z PIC +9.99E+99 BLANK WHEN ZERO.
       01 N PIC 99 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE I = D * D.
           COMPUTE M = 0 - I.
           COMPUTE Q = I - I.
           MOVE D TO A.
           DISPLAY "FINITE   [" A "]".
           MOVE I TO A B C Z.
           DISPLAY "MOVE     [" A "] [" B "] [" C "] [" Z "]".
           MOVE M TO A B C.
           DISPLAY "NEGATIVE [" A "] [" B "] [" C "]".
           MOVE FUNCTION SQRT (I) TO B.
           DISPLAY "FUNCTION [" B "]".
           MOVE Q TO A Z.
           DISPLAY "NAN      [" A "] [" Z "]".
           COMPUTE A B = I.
           DISPLAY "COMPUTE  [" A "] [" B "]".
           COMPUTE A = M - 1.
           DISPLAY "COMPUTE  [" A "]".
           MOVE 1 TO A.
           COMPUTE A ROUNDED MODE IS PROHIBITED = 1.2345.
           COMPUTE N ROUNDED MODE IS PROHIBITED = 2.5.
           DISPLAY "PROHIBIT [" A "] " N.
           COMPUTE A ROUNDED MODE IS PROHIBITED = D.
           COMPUTE N ROUNDED MODE IS PROHIBITED = 123.
           DISPLAY "TOO FAR  [" A "] " N.
           STOP RUN.
