      *>--- conformance-case
      *> id: trig_log_arc_and_annuity_to_five_decimals
      *> rules: [1989-RV-A.2.5.4-1, 1989-RV-A.2.7.4-1,
      *>    1989-RV-A.2.10.4-1, 1989-RV-A.2.20.4-1, 1989-RV-A.2.21.4-1,
      *>    1989-RV-A.2.39.4-1, 1989-RV-A.2.43.4-1, 1989-RV-A.2.6.4-1,
      *>    1989-RV-A.2.6.4-2, RV-15.8.4-1, RV-15.9.4-1, RV-15.10.4-1,
      *>    RV-15.20.4-1, RV-15.55.4-1, RV-15.56.4-1, RV-15.82.4-1,
      *>    RV-15.89.4-1, 2014-RV-15.51.3-1, 2014-RV-15.9-p1,
      *>    2014-RV-15.17-p1, 2014-RV-15.6-T22.3, RV-15.6-T21.3,
      *>    2002-RV-15.44.3-1, 2014-RV-15.52.3-1]
      *> accept: {from: 85}
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.5.4 RV1: "The returned value is the approximation of
      *> the arccosine of argument-1 and is greater than or equal to
      *> zero and less than or equal to pi." The rules of the other
      *> functions speak in the same way: ASIN from -pi/2 to +pi/2.
      *> The arguments are ordinary ones and the result is rounded to
      *> five decimals, which any approximation gives.
      *>   ACOS: -1 pi = 3.1415927; -0.5 2 pi / 3 = 2.0943951; 0.5
      *>     pi / 3 = 1.0471976; 1 zero.
      *>   ASIN: -1 -pi/2 = -1.5707963; 0.5 pi / 6 = 0.5235988; 1 pi/2.
      *>   SIN of 0.5 0.4794255, of -2 -0.9092974; COS of 0 1, of 2
      *>     -0.4161468; TAN of 0.5 0.5463025, of 2 -2.1850399.
      *>   LOG of 2 0.6931472, of 0.5 -0.6931472; LOG10 of 2 0.3010300,
      *>     of 0.01 -2.
      *>   ANNUITY: rate zero, 4 periods, 1 / 4 (§1989:A.2.6.4 RV1);
      *>     rate 0.1, 12 periods, 0.1 / (1 - 1.1 ** -12), where
      *>     1.1 ** 12 = 3.1384284, 0.1467633 (RV2).
      *> A compiler that gives degrees, another branch of an arc
      *> function, the natural logarithm for LOG10 or the interest paid
      *> at the start of a period (0.1334212) fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TRIGFIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E  PIC -9.9(5).
       01  M1 PIC S9V9 VALUE -1.
       01  MH PIC S9V9 VALUE -0.5.
       01  M2 PIC S9V9 VALUE -2.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE E ROUNDED = FUNCTION ACOS (M1).
           DISPLAY "ACOS -1     " E.
           COMPUTE E ROUNDED = FUNCTION ACOS (MH).
           DISPLAY "ACOS -0.5   " E.
           COMPUTE E ROUNDED = FUNCTION ACOS (0.5).
           DISPLAY "ACOS 0.5    " E.
           COMPUTE E ROUNDED = FUNCTION ACOS (1).
           DISPLAY "ACOS 1      " E.
           COMPUTE E ROUNDED = FUNCTION ASIN (M1).
           DISPLAY "ASIN -1     " E.
           COMPUTE E ROUNDED = FUNCTION ASIN (0.5).
           DISPLAY "ASIN 0.5    " E.
           COMPUTE E ROUNDED = FUNCTION ASIN (1).
           DISPLAY "ASIN 1      " E.
           COMPUTE E ROUNDED = FUNCTION SIN (0.5).
           DISPLAY "SIN 0.5     " E.
           COMPUTE E ROUNDED = FUNCTION SIN (M2).
           DISPLAY "SIN -2      " E.
           COMPUTE E ROUNDED = FUNCTION COS (0).
           DISPLAY "COS 0       " E.
           COMPUTE E ROUNDED = FUNCTION COS (2).
           DISPLAY "COS 2       " E.
           COMPUTE E ROUNDED = FUNCTION TAN (0.5).
           DISPLAY "TAN 0.5     " E.
           COMPUTE E ROUNDED = FUNCTION TAN (2).
           DISPLAY "TAN 2       " E.
           COMPUTE E ROUNDED = FUNCTION LOG (2).
           DISPLAY "LOG 2       " E.
           COMPUTE E ROUNDED = FUNCTION LOG (0.5).
           DISPLAY "LOG 0.5     " E.
           COMPUTE E ROUNDED = FUNCTION LOG10 (2).
           DISPLAY "LOG10 2     " E.
           COMPUTE E ROUNDED = FUNCTION LOG10 (0.01).
           DISPLAY "LOG10 0.01  " E.
           COMPUTE E ROUNDED = FUNCTION ANNUITY (0 4).
           DISPLAY "ANNUITY 0   " E.
           COMPUTE E ROUNDED = FUNCTION ANNUITY (0.1 12).
           DISPLAY "ANNUITY 0.1 " E.
           STOP RUN.
