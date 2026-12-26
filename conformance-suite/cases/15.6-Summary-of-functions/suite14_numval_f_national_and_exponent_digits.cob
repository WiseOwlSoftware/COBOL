      *>--- conformance-case
      *> id: suite14_numval_f_national_and_exponent_digits
      *> rules: [2014-RV-15.6-T22.58, RV-15.6-T21.63, 2014-AR-15.64.2-1,
      *>    AR-15.69.3-1]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:15.6 Table 22 row 58: "NUMVAL-F | Anum1 or Nat1 | Num"
      *> §2014:15.64.2 AR1: "n is one, two, three, or four digits
      *> representing the exponent"
      *> A national item with a lowercase national e is 1.5 times 10 to
      *> the power 2. The exponent is written with one, two, three and
      *> four digits, each 12 times 10; five digits are not the format,
      *> so the condition EC-ARGUMENT-FUNCTION exists and the receiver
      *> keeps zero. So it is with a sign and no digit after it. A
      *> compiler that takes no national argument, limits
      *> the exponent to three digits (the 2002 rule) or takes five
      *> fails.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W135QRKO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC N(8) VALUE N" 1.5e+2 ".
       01 X.
          05 PIC X(10) VALUE "12E+1".
          05 PIC X(10) VALUE "12E+01".
          05 PIC X(10) VALUE "12E+001".
          05 PIC X(10) VALUE "12E+0001".
          05 PIC X(10) VALUE "12E+00001".
          05 PIC X(10) VALUE "12E+".
       01 REDEFINES X.
          05 V PIC X(10) OCCURS 6.
       01 I PIC 9.
       01 R PIC -ZZ9.9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       D-P.
           DISPLAY "NOT THE FORMAT".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M-1 SECTION.
       M-P.
           MOVE FUNCTION NUMVAL-F(N) TO R
           DISPLAY "NATIONAL " R
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 6
               MOVE ZERO TO R
               MOVE FUNCTION NUMVAL-F(V(I)) TO R
               DISPLAY V(I) R
           END-PERFORM
           STOP RUN.
