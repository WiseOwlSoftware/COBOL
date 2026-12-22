      *>--- conformance-case
      *> id: pb4568_wide_argument_beside_sdidi
      *> rules: [RV-15.4.1-p5, RV-15.71.4-2, RV-15.72.4-2, RV-15.64.4-1,
      *>    RV-15.77.4-1, RV-15.88.4-1, RV-15.76.4-1, DOC-A.1-123,
      *>    RV-15.6-T21.58, RV-15.6-T21.70]
      *> accept: {from: 2002}
      *> requires: [A.3-22]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: every line evaluates a 39-digit expression or a
      *>   floating-point literal such as 1.0E40 under native arithmetic,
      *>   "an implementor-defined method of evaluating an arithmetic
      *>   expression" (§2002:8.8.1.2 p1); the exact values below are
      *>   WiseOwl COBOL's documented precision (docs/CONFORMANCE.md
      *>   DOC-A.1-123), and F2's representation is the implementor's
      *>   (§2002:13.16.58.3 GR13).
      *> Under NATIVE arithmetic a function argument that is an
      *> arithmetic expression of 39 to 77 digits enters EXACTLY beside
      *> an argument the SDIDI carries (a floating-point literal, a
      *> power) or a FLOAT-LONG one, so a selection agrees with the
      *> compiler's own relation and MOD keeps every digit.
      *> §2002:15.58.3 RV2: "The comparisons used to determine the
      *> greatest valued argument are made according to the rules for
      *> simple conditions." §2002:15.59.3 RV2 the same for the least.
      *> §2002:8.8.4.1.1.3 p1: "a comparison is made with respect to
      *> the algebraic value of the operands". §2002:15.52.3 RV1: MOD is
      *> "((argument-1) - ((argument-2) * FUNCTION INTEGER
      *> ((argument-1) / (argument-2))))"; §2002:15.64.3 RV1 REM the
      *> same over INTEGER-PART.
      *>
      *> EXPECTED VALUES, DERIVED (Python integers): BIG = 10**18 - 1,
      *> K3 = 999, P = BIG * BIG * K3 =
      *> 998999999999999998002000000000000000999 (39 digits);
      *> Q = 9.98999999999999998002E38 = P - 999 exactly (an SDIDI).
      *>   REL   P - 1 < P is true.
      *>   OMAX  ORD-MAX (P - 1, P, x) = 2 for x = 2.0E0, the FLOAT-LONG
      *>         item F2 (2) and 2 ** 0.5: P is the greatest.
      *>   OMIN  ORD-MIN (P, P - 1, 1.0E50) = 2.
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
       01 F2  USAGE FLOAT-LONG VALUE 2.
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
           STOP RUN.
