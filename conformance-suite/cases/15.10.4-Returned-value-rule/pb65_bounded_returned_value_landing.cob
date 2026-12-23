*>--- conformance-case
*> id: pb65_bounded_returned_value_landing
*> rules: [RV-15.10.4-1, RV-15.11.4-1, RV-15.75.4-1, FMT-15.10.2,
*>    FMT-15.11.2, GR-14.7.4.3-2, GR-14.7.4.3-4, GR-14.9.8.4-2,
*>    2014-RV-15.10.3-1, 2014-RV-15.11.3-1, 2014-RV-15.70.3-1]
*> accept: {from: 2002}
*> requires: [A.3-22]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: the nine-place digits rest on the implementor's approximations: when "a numeric or integer function does
*>   not have an equivalent arithmetic expression, its returned value is implementor-defined unless otherwise specified in
*>   the function definition" (§2002:15.3.1), ASIN's value "is the approximation of the arcsine" (§2002:15.9.3 RV1),
*>   and FRACP/RFRACP rest on the float-long precision, whose "size and permitted range of values" the implementor defines
*>   (§2002:13.16.58.3 GR12).
      *> A function whose returned-value rule bounds its value, landed in a fixed-point receiver with and
      *> without ROUNDED, beside an unbounded one (SQRT).
      *> 15.10.4 1): ASIN's returned value "is greater than or equal to -p/2 and less than or equal to +p/2";
      *> 15.8.4 1): ACOS's "is greater than or equal to zero and less than or equal to π"; 15.11.4 1): ATAN's
      *> lies strictly inside +-pi/2; 15.75.4 1): RANDOM's "is greater than or equal to zero and less than one".
      *> Those rules bound the RETURNED value, the 15.4 temporary, which the binary64 approximations here
      *> satisfy. The value STORED is governed by 14.9.8.4 2) (14.6.8, 14.7.4, 14.7.5), never by the bound.
      *> The no-phrase legs TRUNCATE at the receiver's nine places (14.7.4.3 2) "If the ROUNDED phrase is not
      *> specified, execution is as if ROUNDED MODE IS TRUNCATION had been specified"), so they land inside
      *> the bound: ASIN1 1.570796326, ACOSM 3.141592653, ATANB 1.570796326, ASINH 0.523598775 (asin(0.5) =
      *> 0.52359877559...), FRACP 0.999999999, SQRTC 0.999999999 (sqrt(0.999999999) is the binary64
      *> 0.99999999949999995...), SQRTD 0.999999999 (0.99999999994999999...).
      *> The ROUNDED legs round to the nearest nine-place value (14.7.4.3 4), the bare ROUNDED being
      *> NEAREST-AWAY-FROM-ZERO by 11.9.6.3 2)), which lies PAST the bound where the bound is irrational or
      *> open: RASIN1 1.570796327 (1.5707963267948965...), RASINM -1.570796327, RACOSM 3.141592654
      *> (3.1415926535897931...), RFRACP 1.000000000 (the FLOAT-LONG 5.9999999996 minus 5 is 0.99999999959999996...),
      *> RSQRTD 1.000000000, RASINH 0.523598776.
      *> Each W9 is shown through the numeric-edited E9, whose picture fixes the output.
      *> WHY EACH LEG CAN FAIL: a clamp prints the old values on the ROUNDED legs; a store that ignores the
      *> ROUNDED phrase prints the truncated values there; a 20,000-draw RANDOM population with a value of 1
      *> or more counts it in GE1HITS (the RETURNED value's bound, which does hold).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB65BOUNDLANDING.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W9    PIC S9V9(9) SIGN LEADING SEPARATE.
       01 E9    PIC +9.9(9).
       01 FSRC  USAGE FLOAT-LONG.
       01 RND   PIC 9V9(9).
       01 HITS  PIC 9(6) VALUE 0.
       01 I     PIC 9(6).
       PROCEDURE DIVISION.
           COMPUTE W9 = FUNCTION ASIN(1)
           MOVE W9 TO E9
           DISPLAY "ASIN1 =" E9
           COMPUTE W9 = FUNCTION ASIN(-1)
           MOVE W9 TO E9
           DISPLAY "ASINM =" E9
           COMPUTE W9 = FUNCTION ACOS(-1)
           MOVE W9 TO E9
           DISPLAY "ACOSM =" E9
           COMPUTE W9 = FUNCTION ATAN(1000000000000000000)
           MOVE W9 TO E9
           DISPLAY "ATANB =" E9
           COMPUTE W9 = FUNCTION ASIN(0.5)
           MOVE W9 TO E9
           DISPLAY "ASINH =" E9
           MOVE 5.9999999996 TO FSRC
           COMPUTE W9 = FUNCTION FRACTION-PART(FSRC)
           MOVE W9 TO E9
           DISPLAY "FRACP =" E9
           COMPUTE W9 = FUNCTION SQRT(0.999999999)
           MOVE W9 TO E9
           DISPLAY "SQRTC =" E9
           COMPUTE W9 = FUNCTION SQRT(0.9999999999)
           MOVE W9 TO E9
           DISPLAY "SQRTD =" E9
      *> The ROUNDED legs: the nearest nine-place value, past the bound where the bound is irrational.
           COMPUTE W9 ROUNDED = FUNCTION ASIN(1)
           MOVE W9 TO E9
           DISPLAY "RASIN1=" E9
           COMPUTE W9 ROUNDED = FUNCTION ASIN(-1)
           MOVE W9 TO E9
           DISPLAY "RASINM=" E9
           COMPUTE W9 ROUNDED = FUNCTION ACOS(-1)
           MOVE W9 TO E9
           DISPLAY "RACOSM=" E9
           COMPUTE W9 ROUNDED = FUNCTION FRACTION-PART(FSRC)
           MOVE W9 TO E9
           DISPLAY "RFRACP=" E9
      *> ... and SQRT, which states no bound: it rounds the same way, so the bounded functions are no
      *> different from it.
           COMPUTE W9 ROUNDED = FUNCTION SQRT(0.9999999999)
           MOVE W9 TO E9
           DISPLAY "RSQRTD=" E9
           COMPUTE W9 ROUNDED = FUNCTION ASIN(0.5)
           MOVE W9 TO E9
           DISPLAY "RASINH=" E9
           COMPUTE RND = FUNCTION RANDOM(1)
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 20000
               COMPUTE RND = FUNCTION RANDOM
               IF RND NOT < 1 ADD 1 TO HITS END-IF
           END-PERFORM
           DISPLAY "GE1HITS=" HITS
           STOP RUN.
