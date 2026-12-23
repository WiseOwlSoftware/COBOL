      *>--- conformance-case
      *> id: pb6069_mod_rem_integer_argument_rounded_2014
      *> rules: [RV-15.64.4-1, RV-15.77.4-1, RV-15.49.4-1,
      *>    2014-RV-15.60.3-1]
      *> accept: [2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB6069 - under ARITHMETIC IS STANDARD at 2014 MOD, REM and
      *> INTEGER-PART are their equivalent arithmetic expressions, and the
      *> FUNCTION INTEGER inside each rounds its argument to 31 digits.
      *>   §2014:15.60.3 RV1 MOD: "((argument-1) - ((argument-2) *
      *>     FUNCTION INTEGER ((argument-1) / (argument-2))))"
      *>   §2014:15.72.3 RV1 REM: the same with FUNCTION INTEGER-PART
      *>   §2014:15.45.3 RV1 INTEGER-PART: "(FUNCTION SIGN (argument-1) *
      *>     FUNCTION INTEGER (FUNCTION ABS (argument-1)))"
      *>   §2014:8.8.1.3.1.3.1 situation 2: a standard intermediate data
      *>     item that "is the argument of a function and there is no
      *>     equivalent arithmetic expression defined for the rules of the
      *>     function" is rounded to 31 digits; the 2014 INTEGER function
      *>     has none (VCR row 7.81).
      *> Hand derivation, A = 0 - (B * 10 + 7) with B 31 nines, so
      *> A = -99999999999999999999999999999997 (32 digits):
      *>   A / 3 = -33333333333333333333333333333332.33..., cut to 32
      *>   digits -33333333333333333333333333333332; rounded to 31 digits
      *>   (away from zero) -33333333333333333333333333333330; INTEGER of
      *>   it the same; 3 * it -99999999999999999999999999999990;
      *>   A - that = -7. REM: INTEGER (ABS (q)) is the same 32-digit
      *>   integer rounded, so -7 too. At 2002 the argument "is not
      *>   rounded" (§2002:15.34.3 RV1) and both are -1.
      *>   INTEGER-PART (1 / K * K), K = 3: the argument is the 32-digit
      *>   .99999999999999999999999999999999, ABS of it rounded to 31 digits
      *>   is 1, so 1 (at 2002, 0).
      *> A leg fails if the inner INTEGER takes its argument unrounded
      *> (-1, -1, 0) or if the 32-digit model is not in force.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6069MOD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 3.
       01 B PIC 9(31) VALUE 9999999999999999999999999999999.
       01 R PIC S9(31).
       01 IP PIC S9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = FUNCTION MOD (0 - (B * 10 + 7), 3)
           IF R = -7 DISPLAY "MOD OK" ELSE DISPLAY "MOD BAD" END-IF
           COMPUTE R = FUNCTION REM (0 - (B * 10 + 7), 3)
           IF R = -7 DISPLAY "REM OK" ELSE DISPLAY "REM BAD" END-IF
           COMPUTE IP = FUNCTION INTEGER-PART (1 / K * K)
           IF IP = 1 DISPLAY "IP OK" ELSE DISPLAY "IP BAD" END-IF
           STOP RUN.
