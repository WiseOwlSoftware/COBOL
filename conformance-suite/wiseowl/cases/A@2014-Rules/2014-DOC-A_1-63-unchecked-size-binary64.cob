      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-size-binary64
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-SIZE-OVERFLOW and EC-SIZE-UNDERFLOW of the operations
      *>   that A.1 item 123 evaluates in binary64 although no
      *>   operand is a floating-point data item: a product whose
      *>   receivers are all floating-point, of items and of
      *>   literals, and a power with a fractional exponent whatever
      *>   the receiver is.
      *> The result is an infinity or 0. R = R + 1.0E+308 is true
      *>   of an infinity and of no finite value. A fixed-point
      *>   receiver holds 0. An operation that uses the infinity goes
      *>   on.
      *> The product of the same literals into N is exact: 10 **
      *>   400 divided by 10 ** 398 is 100. A power with an integer
      *>   exponent is exact too, and R takes the largest finite
      *>   value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63B6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 9999999999999999999999999999999.
       01 T PIC 9V9(30) VALUE 0.000000000000000000000000000001.
       01 H PIC 9V9 VALUE 0.5.
       01 R FLOAT-LONG VALUE 5.
       01 N PIC 9(5) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = A * A * A * A * A * A * A * A * A * A * A.
           PERFORM SHOW-R.
           COMPUTE R = 0 - A * A * A * A * A * A * A * A * A * A * A.
           IF R < -1.0E+300 AND R = R + 1.0E+308
               DISPLAY "MINUS INFINITY".
           COMPUTE R = T * T * T * T * T * T * T * T * T * T * T.
           PERFORM SHOW-R.
           COMPUTE R = 1.0E+200 * 1.0E+200.
           PERFORM SHOW-R.
           COMPUTE N = 1.0E+200 * 1.0E+200 / 1.0E+398.
           DISPLAY "LITERALS EXACT " N.
           COMPUTE R = A ** (10 + H).
           PERFORM SHOW-R.
           COMPUTE R = A ** (- 10 - H).
           PERFORM SHOW-R.
           COMPUTE R = 1.0E+300 ** 2.5.
           PERFORM SHOW-R.
           COMPUTE N = A ** (10 + H).
           DISPLAY "POWER INTO FIXED " N.
           COMPUTE N = 1 + A ** (10 + H).
           DISPLAY "POWER PLUS 1 INTO FIXED " N.
           MOVE 7 TO N.
           COMPUTE N = 1 / (A ** (10 + H)).
           DISPLAY "1 / POWER INTO FIXED " N.
           IF A ** (10 + H) > A DISPLAY "POWER GREATER".
           IF 1 + A ** (10 + H) > A DISPLAY "POWER PLUS 1 GREATER".
           COMPUTE R = A ** 20.
           IF R > 1.79E+308 AND R NOT = R + 1.0E+308
               DISPLAY "INTEGER POWER FINITE".
           STOP RUN.
       SHOW-R.
           EVALUATE TRUE
             WHEN R = 0 DISPLAY "ZERO"
             WHEN R > 1.0E+300 AND R = R + 1.0E+308
               DISPLAY "INFINITY"
             WHEN OTHER DISPLAY "FINITE " R
           END-EVALUATE.
