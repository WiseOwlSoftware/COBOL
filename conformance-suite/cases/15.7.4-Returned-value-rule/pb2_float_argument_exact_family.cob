*>--- conformance-case
*> id: pb2_float_argument_exact_family
*> rules: [RV-15.7.4-1, RV-15.44.4-1, RV-15.49.4-1,
*>    RV-15.71.4-1, RV-15.72.4-1, RV-15.76.4-1, RV-15.77.4-1,
*>    AR-15.81.3-1, RV-15.81.4-1, FMT-15.7.2, FMT-15.42.2,
*>    DOC-A.1-92, RV-15.6-T21.70, 2014-RV-15.40.3-1,
*>    2014-RV-15.71.3-1, 2014-AR-15.76.2-1, 2014-RV-15.6-T22.65,
*>    2014-RV-15.6-T22.75, 2014-RV-15.6-T22.50, RV-15.6-T21.54,
*>    2014-RV-15.6-T22.51, RV-15.6-T21.55, RV-15.6-T21.56,
*>    2014-RV-15.66.3-1, 2014-RV-15.67.3-1, 2014-RV-15.7.3-1,
*>    2014-RV-15.45.3-1, 2014-RV-15.72.3-1, 2014-RV-15.6-T22.52,
*>    2014-RV-15.76.3-1]
*> accept: {from: 2002}
*> requires: [A.3-22]
*> source-format: free
*>---
      *> PB2 - a FLOATING-POINT argument to an exact-family intrinsic. Each argument rule below requires
      *> class numeric, and a FLOAT-LONG item is of class numeric, so every call is legal COBOL. MOD is the
      *> exception: "Argument-1 and argument-2 shall be integers" (§2002:15.52.2 AR1, §2023:15.64.3 AR1), and a
      *> floating-point item is not an integer data item, so MOD takes integer items here; REM's rule is
      *> "shall be of class numeric" (§2002:15.64.2 AR1, §2023:15.77.3 AR1), so REM keeps the float pair.
      *>
      *> Each result is moved to the numeric-edited item OUT (PIC +99.999) before DISPLAY: the DISPLAY form of
      *> a floating-point or signed scaled item is the implementor's conversion (§2002:14.8.10.3 GR1), while
      *> the edited picture fixes the text. Every operand and result is exact in binary, so the values are
      *> fixed. The sign-discriminating pairs are the point of the fixture, because a wrong body agrees with a
      *> right one on positive operands:
      *>   MOD          floored  - result takes the sign of argument-2 => MOD(-7,3)  =  2
      *>   REM          truncated- result takes the sign of argument-1 => REM(-7,3)  = -1
      *>   INTEGER      greatest integer NOT GREATER than the argument => INTEGER(-3.5)      = -4
      *>   INTEGER-PART the integer part, truncated toward zero        => INTEGER-PART(-3.5) = -3
      *>   then SIGN(-3.5) = -1, ABS(-3.5) = 3.5, FRACTION-PART(3.5) = 0.5, and over (3.5, 7.25): MAX 7.25,
      *>   MIN 3.5, SUM 10.75, MEAN 5.375, RANGE 3.75, MEDIAN 5.375, MIDRANGE 5.375, ORD-MAX 2, ORD-MIN 1;
      *>   last, ABS(-3.5) into the fixed-point FX gives 3.50.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2FLOATARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    USAGE FLOAT-LONG VALUE -7.0.
       01 B    USAGE FLOAT-LONG VALUE 3.0.
       01 AI   PIC S9(4) VALUE -7.
       01 BI   PIC S9(4) VALUE 3.
       01 C    USAGE FLOAT-LONG VALUE -3.5.
       01 D    USAGE FLOAT-LONG VALUE 3.5.
       01 E    USAGE FLOAT-LONG VALUE 7.25.
       01 R    USAGE FLOAT-LONG.
       01 FX   PIC S9(4)V99 VALUE 0.
       01 OUT  PIC +99.999.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION MOD(AI BI)
           MOVE R TO OUT
           DISPLAY OUT
           COMPUTE R = FUNCTION REM(A B)
           MOVE R TO OUT
           DISPLAY OUT
           COMPUTE R = FUNCTION INTEGER(C)
           MOVE R TO OUT
           DISPLAY OUT
           COMPUTE R = FUNCTION INTEGER-PART(C)
           MOVE R TO OUT
           DISPLAY OUT
           COMPUTE R = FUNCTION SIGN(C)
           MOVE R TO OUT
           DISPLAY OUT
           COMPUTE R = FUNCTION ABS(C)
           MOVE R TO OUT
           DISPLAY OUT
           COMPUTE R = FUNCTION FRACTION-PART(D)
           MOVE R TO OUT
           DISPLAY OUT
           COMPUTE R = FUNCTION MAX(D E)
           MOVE R TO OUT
           DISPLAY OUT
           COMPUTE R = FUNCTION MIN(D E)
           MOVE R TO OUT
           DISPLAY OUT
           COMPUTE R = FUNCTION SUM(D E)
           MOVE R TO OUT
           DISPLAY OUT
           COMPUTE R = FUNCTION MEAN(D E)
           MOVE R TO OUT
           DISPLAY OUT
           COMPUTE R = FUNCTION RANGE(D E)
           MOVE R TO OUT
           DISPLAY OUT
           COMPUTE R = FUNCTION MEDIAN(D E)
           MOVE R TO OUT
           DISPLAY OUT
           COMPUTE R = FUNCTION MIDRANGE(D E)
           MOVE R TO OUT
           DISPLAY OUT
           COMPUTE R = FUNCTION ORD-MAX(D E)
           MOVE R TO OUT
           DISPLAY OUT
           COMPUTE R = FUNCTION ORD-MIN(D E)
           MOVE R TO OUT
           DISPLAY OUT
           COMPUTE FX = FUNCTION ABS(C)
           MOVE FX TO OUT
           DISPLAY OUT
           STOP RUN.
