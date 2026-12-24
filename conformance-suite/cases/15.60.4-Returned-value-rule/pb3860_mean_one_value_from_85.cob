      *>--- conformance-case
      *> id: pb3860_mean_one_value_from_85
      *> rules: [RV-15.60.4-1]
      *> accept: {from: 85}
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> PB3860 - FUNCTION MEAN HAS ONE VALUE, WHATEVER RECEIVES IT, in
      *> the legs every edition can write (no ROUNDED MODE phrase).
      *> 15.60.4 r1c gives the equivalent arithmetic expression
      *> ((argument-11 + ... + argument-1n) / n), and under native
      *> arithmetic 15.4.1 grants "an implementor-defined approximation
      *> of the value of that expression". WiseOwl COBOL's
      *> determination is the standard-mode value, the SDIDI quotient,
      *> in every mode and for every receiver. The mean here is 5E-10
      *> (1E-8 and nineteen zeros, divided by 20). Rounding with no
      *> MODE phrase takes the value nearest, and away from zero on a
      *> tie, so 5E-10 is 1E-9 in a PIC S9V9(9): 1985 ROUNDED increases
      *> the absolute value by one when the excess begins with five or
      *> more, and 2023 implies NEAREST-AWAY-FROM-ZERO (11.9.6).
      *> A: the function nested in an arithmetic expression (* 1), bare
      *>    ROUNDED: +0.000000001. A quotient cut at 9 places before the
      *>    store would round 0 and print +0.000000000.
      *> B: the negative mean, bare ROUNDED: -0.000000001.
      *> C: the relation condition against the exact 5E-10 holds (EQ),
      *>    and the function exceeds zero (GT): the relation has no
      *>    receiver to take a number of places from.
      *> cite.py --check §2023:15.60.4 "The equivalent arithmetic
      *>   expression is as follows" -> OK 15.60.4 1)
      *> cite.py --check §2023:15.4.1 "an implementor-defined
      *>   approximation of the value of that expression" -> OK 15.4.1
      *> cite.py --check §2023:11.9.6.3 "DEFAULT ROUNDED MODE IS
      *>   NEAREST-AWAY-FROM-ZERO is implied" -> OK 11.9.6.3 2)
      *> cite.py --check §1985:VI.6.4.1 "whenever the most significant
      *>   digit of the excess is greater than or equal to five" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3860MN85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R9   PIC S9V9(9)    SIGN LEADING SEPARATE.
       01 A    PIC S9V9(8)    VALUE 0.00000001.
       01 NA   PIC S9V9(8)    VALUE -0.00000001.
       01 R9-E PIC +9.999999999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R9 ROUNDED =
               FUNCTION MEAN(A 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0)
               * 1.
           MOVE R9 TO R9-E.
           DISPLAY "A=" R9-E.
           COMPUTE R9 ROUNDED =
               FUNCTION MEAN(NA 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0).
           MOVE R9 TO R9-E.
           DISPLAY "B=" R9-E.
           IF FUNCTION MEAN(A 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0)
                   = 0.0000000005
               DISPLAY "C1=EQ"
           ELSE
               DISPLAY "C1=NE".
           IF FUNCTION MEAN(A 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0)
                   > 0
               DISPLAY "C2=GT"
           ELSE
               DISPLAY "C2=LE".
           STOP RUN.
       END PROGRAM PB3860MN85.
