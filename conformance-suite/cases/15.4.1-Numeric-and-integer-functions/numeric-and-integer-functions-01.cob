      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4750_exact_past_the_wide_form_variance_present_value_85
      *> rules: [RV-15.4.1-1]
      *>---
      *> kb/Work PB4750: the exact variance of
      *> pb4750_exact_past_the_wide_form_variance_present_value is
      *> witnessed with FUNCTION ABS, which COBOL-2002
      *> introduced (ISO/IEC 1989:2002 Clause 15, COBOL1502), so under --std 85
      *> the program is refused at ABS and no lane is reached.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4750E85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R   PIC S9(9)V9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION ABS (-1).
           STOP RUN.
       END PROGRAM PB4750E85.
      *>--- test
      *> id: pb4797_working_numerators_past_the_value_range_85
      *> rules: [RV-15.4.1-1]
      *>---
      *> kb/Work PB4797: pb4797_working_numerators_past_the_value_range
      *> uses a floating-point numeric literal, which COBOL-2002 introduced
      *> (ISO §2023:8.3.3.3.3 1; COBOL0900), so under --std 85
      *> the program is refused at the literal and no lane is reached.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4797E85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R   PIC S9(9)V9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION VARIANCE (1, 2.0E+3072).
           STOP RUN.
       END PROGRAM PB4797E85.
      *>--- test
      *> id: pb4075_wide_argument_consumers
      *> rules: [RV-15.4.1-1, DOC-A.1-123]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5108: accepted from 2002 only. Legs 1 and 2 DISPLAY a numeric function, which X3.23-1985
      *> Amendment 1 admits only in an arithmetic expression (IV 4.3.8.3.3 SR4; 2002 Annex F.2 item 60 removed
      *> that), and the 39-digit value has no 85 data item to hold it (18 digits, VI 6.4.4).
      *> kb/Work PB4075 (docs/CONFORMANCE.md DOC-A.1-123): a
      *> FUNCTION argument that is an arithmetic expression of 39 to
      *> 77 digits reaches MEAN and the binary64-family functions as
      *> its EXACT value, as it reaches ABS, MOD and MAX (kb/Work
      *> PB3953, pb3953_function_argument_int128_window). It used to
      *> arrive as its 34-digit round-to-odd image.
      *> ISO 8.8.1.3: "Native arithmetic is an implementor-defined
      *> method of evaluating an arithmetic expression, an
      *> arithmetic statement, the SUM clause, and all integer and
      *> numeric functions." (cite.py: OK 8.8.1.3). The standard
      *> fixes no width for that temporary, so CLAUDE.md rule 1
      *> makes GnuCOBOL the answer, and its argument temporary is
      *> arbitrary-precision. The functions' own rules make the
      *> value depend on every digit:
      *>   15.60.4 r1 (MEAN): the arithmetic mean, one quotient of
      *>     the exact sum;
      *>   15.82.4 r1 (SIN), 15.20.4 r1 (COS), 15.89.4 r1 (TAN): the
      *>     approximation of the sine, cosine, tangent of
      *>     argument-1;
      *>   15.55.4 r1 (LOG), 15.8.4 r1 (ACOS): the approximation of
      *>     the logarithm / arccosine of argument-1.
      *>
      *> EXPECTED VALUES, DERIVED (BIG = 10**18 - 1, K3 = 999,
      *> P = BIG * BIG * K3 = 998999999999999998002000000000000000999,
      *> 39 digits; oracle: Python decimal at 400 digits, pi by
      *> Machin, Taylor series over the angle reduced modulo 2*pi):
      *>   Leg 1 MEAN (P, 1) = (P + 1) / 2 =
      *>     499499999999999999001000000000000000500, ONE rounding to
      *>     34 digits (NEAREST-AWAY, the native intermediate
      *>     rounding) drops 00500, below the half:
      *>     499499999999999999001000000000000000000. Rounding the
      *>     image first and then the quotient showed
      *>     499499999999999999001000000000000100000.
      *>   Leg 2 MEAN (P, 1, 2) = (P + 3) / 3 =
      *>     332999999999999999334000000000000000334, so
      *>     332999999999999999334000000000000000000.
      *>   Leg 3 SIN (P) = 0.9325597113900649868..., stored
      *>     truncated at 8 places: +0.93255971. (The sine of the
      *>     image is -0.929...)
      *>   Leg 4 COS (P) = 0.3610157679272176832...: +0.36101576.
      *>   Leg 5 TAN (P) = 2.5831550703294294821...: +2.58315507.
      *>   Leg 6 X = 1 + 10**-17, Y = 1 - 10**-17 (18 digits each):
      *>     X * Y = 1 - 10**-34, and V = X * Y * X * Y =
      *>     1 - 2*10**-34 + 10**-68, a 68-digit value. LOG (V) =
      *>     -2*10**-34, binary64 -2E-34; times 10**34 into
      *>     S9(9)V9(3) ROUNDED: -000000002.000. The image of V is
      *>     1 - 10**-34 (34 digits), whose logarithm is -10**-34:
      *>     the product -000000001.000.
      *>   Leg 7 ACOS (V) = sqrt (2 * (2*10**-34 - 10**-68)) =
      *>     2E-17 to binary64; times 10**17 into S9(5)V9(5)
      *>     ROUNDED: +00002.00000. (The image's arccosine is
      *>     1.41421E-17 and the product +00001.41421.)
      *> Each leg can fail on its own: leg 1 if MEAN divides the
      *> lowered image (leg 2, a count of 3, holds the quotient's
      *> exponent and rounding), legs 3-5 if the angle reduction
      *> reads the image, legs 6-7 if the logarithm / arccosine is
      *> taken of the image instead of the exact distance from 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4075WA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(18) VALUE 999999999999999999.
       01 K3  PIC 999   VALUE 999.
       01 X   PIC 9V9(17) VALUE 1.00000000000000001.
       01 Y   PIC 9V9(17) VALUE 0.99999999999999999.
       01 S   PIC S9V9(8).
       01 L   PIC S9(9)V9(3).
       01 A   PIC S9(5)V9(5).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY FUNCTION MEAN (BIG * BIG * K3, 1)
           DISPLAY FUNCTION MEAN (BIG * BIG * K3, 1, 2)
           COMPUTE S = FUNCTION SIN (BIG * BIG * K3)
           DISPLAY S
           COMPUTE S = FUNCTION COS (BIG * BIG * K3)
           DISPLAY S
           COMPUTE S = FUNCTION TAN (BIG * BIG * K3)
           DISPLAY S
           COMPUTE L ROUNDED = FUNCTION LOG (X * Y * X * Y) * 10 ** 34
           DISPLAY L
           COMPUTE A ROUNDED = FUNCTION ACOS (X * Y * X * Y) * 10 ** 17
           DISPLAY A
           GOBACK.
       END PROGRAM PB4075WA.
      *>--- test
      *> id: pb4568_wide_argument_beside_sdidi
      *> rules: [RV-15.4.1-1, RV-15.71.4-2, RV-15.72.4-2, RV-15.64.4-1, RV-15.77.4-1, RV-15.88.4-1, RV-15.76.4-1, DOC-A.1-123]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4568 (docs/CONFORMANCE.md DOC-A.1-123): under NATIVE
      *> arithmetic a function argument that is an arithmetic
      *> expression of 39 to 77 digits enters EXACTLY beside an
      *> argument the SDIDI carries (a floating-point literal, a
      *> power) or a binary64 one. It used to enter as its 34-digit
      *> round-to-odd image there, so a selection could contradict
      *> the compiler's own relation and MOD lost every digit.
      *> ISO 15.71.4 2): "The comparisons used to determine the
      *> greatest valued argument are made according to the rules
      *> for simple conditions." 15.72.4 2) the same for the least
      *> (cite.py: OK 15.71.4, OK 15.72.4). 8.8.4.2.4: "a comparison
      *> is made with respect to the algebraic value of the
      *> operands" (cite.py: OK 8.8.4.2.4). 15.64.4 1): MOD is
      *> "((argument-1) - ((argument-2) * FUNCTION INTEGER
      *> ((argument-1) / (argument-2))))" (cite.py: OK); 15.77.4 1)
      *> REM the same over INTEGER-PART. Native evaluation is the
      *> implementor's (8.8.1.3, cite.py: OK), and CLAUDE.md rule 1
      *> makes GnuCOBOL 3.2.0 the answer: it is exact on every leg.
      *>
      *> EXPECTED VALUES, DERIVED (Python integers): BIG = 10**18 - 1,
      *> K3 = 999, P = BIG * BIG * K3 =
      *> 998999999999999998002000000000000000999 (39 digits);
      *> Q = 9.98999999999999998002E38 = P - 999 exactly (an SDIDI).
      *>   REL   P - 1 < P is true.
      *>   OMAX  ORD-MAX (P - 1, P, x) = 2 for x = 2.0E0, the COMP-2
      *>         item F2 (2) and 2 ** 0.5: P is the greatest. The
      *>         images of P - 1 and P are equal, so it answered 1.
      *>   OMIN  ORD-MIN (P, P - 1, 1.0E50) = 2 (it answered 1).
      *>   MOD   P = 1024 * 975585937499999998048828125000000000 +
      *>         999: MOD and REM (P, 2 ** 10) are 999 (they answered
      *>         0); MOD (0 - P, 2 ** 10) is 1024 - 999 = 25 (floored:
      *>         the divisor's sign) and REM -999 (the dividend's).
      *>   SUM   SUM (P, -Q) = 999 (the image gave 100000).
      *>   RANGE RANGE (P, P - 2000, Q) = P - (P - 2000) = 2000 (the
      *>         images gave 200000).
      *>   MEAN, MIDRANGE, MEDIAN of (P, -Q) = 999 / 2 = 499.5 (the
      *>         image gave 50000).
      *>   POS   every argument an SDIDI with a POSITIVE exponent
      *>         (review finding R1-1): they align exactly at their
      *>         negative common scale. SUM (1.0E40, 1.0E5, -1.0E40) =
      *>         100000 (the images gave 0: 10**40 + 10**5 rounds to
      *>         10**40); MEAN (1.0E40, 3.0E5, -1.0E40) = 100000;
      *>         10**40 % 300000 = 100000, so MOD and REM (1.0E40,
      *>         3.0E5) are 100000 (MOD answered 1000000, larger than
      *>         its divisor); MOD (-1.0E40, 3.0E5) = 200000 (floored)
      *>         and REM -100000 (truncated).
      *> Every value is exact in its receiver, so the returned-value
      *> carrier cannot change the expected output.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4568WIDEMIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(18) VALUE 999999999999999999.
       01 K3  PIC 999 VALUE 999.
       01 F2  COMP-2 VALUE 2.
       01 R   PIC -(9)9.
       01 H   PIC -(9)9.9.
       PROCEDURE DIVISION.
           IF BIG * BIG * K3 - 1 < BIG * BIG * K3
              DISPLAY "REL   LT"
           ELSE
              DISPLAY "REL   NOT-LT"
           END-IF
           COMPUTE R = FUNCTION ORD-MAX (BIG * BIG * K3 - 1,
                                         BIG * BIG * K3, 2.0E0)
           DISPLAY "OMAXL " R
           COMPUTE R = FUNCTION ORD-MAX (BIG * BIG * K3 - 1,
                                         BIG * BIG * K3, F2)
           DISPLAY "OMAXF " R
           COMPUTE R = FUNCTION ORD-MAX (BIG * BIG * K3 - 1,
                                         BIG * BIG * K3, 2 ** 0.5)
           DISPLAY "OMAXP " R
           COMPUTE R = FUNCTION ORD-MIN (BIG * BIG * K3,
                                         BIG * BIG * K3 - 1, 1.0E50)
           DISPLAY "OMIN  " R
           COMPUTE R = FUNCTION MOD (BIG * BIG * K3, 2 ** 10)
           DISPLAY "MOD   " R
           COMPUTE R = FUNCTION REM (BIG * BIG * K3, 2 ** 10)
           DISPLAY "REM   " R
           COMPUTE R = FUNCTION MOD (0 - BIG * BIG * K3, 2 ** 10)
           DISPLAY "MODN  " R
           COMPUTE R = FUNCTION REM (0 - BIG * BIG * K3, 2 ** 10)
           DISPLAY "REMN  " R
           COMPUTE R = FUNCTION SUM (BIG * BIG * K3,
                                     -9.98999999999999998002E38)
           DISPLAY "SUM   " R
           COMPUTE R = FUNCTION RANGE (BIG * BIG * K3,
                                       BIG * BIG * K3 - 2000,
                                       9.98999999999999998002E38)
           DISPLAY "RANGE " R
           COMPUTE H = FUNCTION MEAN (BIG * BIG * K3,
                                      -9.98999999999999998002E38)
           DISPLAY "MEAN  " H
           COMPUTE H = FUNCTION MIDRANGE (BIG * BIG * K3,
                                          -9.98999999999999998002E38)
           DISPLAY "MID   " H
           COMPUTE H = FUNCTION MEDIAN (BIG * BIG * K3,
                                        -9.98999999999999998002E38)
           DISPLAY "MED   " H
           COMPUTE R = FUNCTION SUM (1.0E40, 1.0E5, -1.0E40)
           DISPLAY "SUMP  " R
           COMPUTE R = FUNCTION MEAN (1.0E40, 3.0E5, -1.0E40)
           DISPLAY "MEANP " R
           COMPUTE R = FUNCTION MOD (1.0E40, 3.0E5)
           DISPLAY "MODP  " R
           COMPUTE R = FUNCTION REM (1.0E40, 3.0E5)
           DISPLAY "REMP  " R
           COMPUTE R = FUNCTION MOD (-1.0E40, 3.0E5)
           DISPLAY "MODPN " R
           COMPUTE R = FUNCTION REM (-1.0E40, 3.0E5)
           DISPLAY "REMPN " R
           GOBACK.
       END PROGRAM PB4568WIDEMIX.
