      *>--- conformance-case
      *> id: pb257_variance_eae_native
      *> rules: [RV-15.98.4-1, 1989-RV-A.2.45.4-1, 1989-RV-A.2.45.4-2,
      *>    1989-RV-A.2.45.4-3, 2014-RV-15.91.3-1, 2014-RV-15.6-T22.85]
      *> accept: [85, 2002, 2014]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> kb/Work PB257 - FUNCTION VARIANCE's three lettered arms (ISO 15.98.4 r1) on the NATIVE carrier, the
      *> lane 15.4.1 licenses as "an implementor-defined approximation of the value of that expression". The
      *> standard-decimal twin of this fixture is 2014/pb257_variance_eae_arms; this one exists because the
      *> native lane is a SECOND body with its own argument-list handling, and a rule verified in one carrier is
      *> not verified in the other - that is precisely how the two bodies came to disagree about an empty
      *> argument list (one answered a silent 0, the other would have indexed past the end).
      *>   VA1 = FUNCTION VARIANCE(5)        arm (a): (0)                                      -> 0 (DISPLAYed 000000: 9V9(5), implied point)
      *>   VA2 = FUNCTION VARIANCE(1 3)      arm (b): MEAN = 2; ((1-2)**2 + (3-2)**2)/2 = 1 (100000)
      *>   VA3 = FUNCTION VARIANCE(1 2 3)    arm (c): (1 + 0 + 1)/3 = 2/3, truncated at 9V9(5) -> 0.66666 (066666)
      *>   SD2 = FUNCTION STANDARD-DEVIATION(1 3)   15.86.4 r1: SQRT(VARIANCE(1 3)) = 1 (100000)
      *> Arms (a) and (b) are exact in binary64 (x - x is exact and the sums are small integers), so the
      *> approximation latitude does not soften the first two values here. Another implementor's approximation of 1
      *> may be 0.9999999999, so VA2 and SD2 are ROUNDED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB257VARNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VA1 PIC 9V9(5).
       01 VA2 PIC 9V9(5).
       01 VA3 PIC 9V9(5).
       01 SD2 PIC 9V9(5).
       01  VA1-E PIC Z9.99999.
       01  VA2-E PIC Z9.99999.
       01  VA3-E PIC Z9.99999.
       01  SD2-E PIC Z9.99999.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE VA1 = FUNCTION VARIANCE(5)
           MOVE VA1 TO VA1-E
           DISPLAY "VA1=" VA1-E
           COMPUTE VA2 ROUNDED = FUNCTION VARIANCE(1, 3)
           MOVE VA2 TO VA2-E
           DISPLAY "VA2=" VA2-E
           COMPUTE VA3 = FUNCTION VARIANCE(1, 2, 3)
           MOVE VA3 TO VA3-E
           DISPLAY "VA3=" VA3-E
           COMPUTE SD2 ROUNDED = FUNCTION STANDARD-DEVIATION(1, 3)
           MOVE SD2 TO SD2-E
           DISPLAY "SD2=" SD2-E
           STOP RUN.
