*>--- conformance-case
*> id: arith_standard
*> rules: [RV-15.60.4-1, GR-8.8.1.2-3, 2014-RV-15.56.3-1]
*> accept: [2002, 2014]
*> requires: [arithmetic-standard-2002]
*> source-format: free
*>---
      *> ARITHMETIC IS STANDARD (§2002:8.8.1.3): every operation is evaluated in a standard intermediate data
      *> item, a decimal floating-point temporary "with a precision of 32 decimal digits" whose magnitude lies
      *> between 1.0E-999 and 9.99...E+999 (§2002:8.8.1.3.1.1). Each product and quotient is "the exact
      *> product truncated to 32 significant digits" (§2002:8.8.1.3.4) and "the exact quotient truncated to
      *> 32 significant digits" (§2002:8.8.1.3.5); the value is rounded to 31 digits when it is "being moved
      *> to a resultant-identifier for which the ROUNDED phrase has not been specified" (§2002:8.8.1.3.1.3 GR3).
      *> Scaled results are moved to numeric-edited items before DISPLAY, whose picture fixes the output
      *> (§2002:14.8.10.3 GR1 leaves the conversion of any other item to the implementor).
      *> HAND-DERIVED expectations:
      *> W1: 2/7 truncated to 32 digits is 0.28571428571428571428571428571428; times 7 is exactly
      *>     1.99999999999999999999999999999996, truncated to 32 digits 1.9999999999999999999999999999999;
      *>     rounded to 31 digits for the move it is 2, so W1 = 2.00000 (an evaluation that truncated the
      *>     quotient to the receiver's scale first would give 1.99997).
      *> W2: 1.000000001 ** 2 is (operand-1 * operand-1) by §2002:8.8.1.3.6 GR2, exactly
      *>     1.000000002000000001 (19 digits, no truncation).
      *> W3: 9999999999 ** 3 is ((b * b) * b) by §2002:8.8.1.3.6 GR2: b * b = 99999999980000000001 and
      *>     times b = 999999999700000000029999999999 (30 digits), both exact.
      *> W4: each ** 4 is ((b * b) * (b * b)) by §2002:8.8.1.3.6 GR2, exact for a power of ten: 100 ** 4 =
      *>     1E8, then 1E32, 1E128, 1E512; the next 1E512 * 1E512 = 1E1024 is "too large ... to be contained
      *>     in a standard intermediate data item" (§2002:8.8.1.3.1 GR2), so the size error condition exists
      *>     (§2002:14.6.4 GR4), ON SIZE ERROR runs and W4 keeps its value 00000 (§2002:14.6.4 GRL2.1: "the values
      *>     of all of the resultant data items remain unchanged").
      *> MEAN: under standard arithmetic "the returned value shall equal the value of the equivalent
      *>     arithmetic expression" (§2002:15.3.1), and for n arguments the expression of MEAN is
      *>     ((argument-1 + ... + argument-n) / n) (§2002:15.48.3 RV1), so the relation is true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARSTP10AS.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1 PIC 9V9(5).
       01 W2 PIC 9V9(18).
       01 W3 PIC 9(30).
       01 W4 PIC 9(5) VALUE 0.
       01 E1 PIC 9.9(5).
       01 E2 PIC 9.9(18).
       01  W3-E PIC ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ9.
       01  W4-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "ARSTOK".
           COMPUTE W1 = 2 / 7 * 7.
           MOVE W1 TO E1.
           DISPLAY "W1=" E1.
           COMPUTE W2 = 1.000000001 ** 2.
           MOVE W2 TO E2.
           DISPLAY "W2=" E2.
           COMPUTE W3 = 9999999999 ** 3.
           MOVE W3 TO W3-E
           DISPLAY "W3=" W3-E.
           COMPUTE W4 = ((((100 ** 4) ** 4) ** 4) ** 4) ** 4
               ON SIZE ERROR DISPLAY "RANGE-EC"
           END-COMPUTE.
           MOVE W4 TO W4-E
           DISPLAY "W4=" W4-E.
           IF FUNCTION MEAN(1 1 2) = (1 + 1 + 2) / 3
               DISPLAY "MEAN-EAE-OK"
           ELSE
               DISPLAY "MEAN-EAE-DIFFERS"
           END-IF.
           STOP RUN.
