      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4979_functions_over_a_nested_selection_of_a_float_are_binary64_below_2002
      *> rules: [RV-15.98.4-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4979: the refused twin of pb4979_functions_over_a_nested_selection_of_a_float_are_binary64. USAGE
      *> FLOAT-LONG is a COBOL-2002 introduction, so below 2002 the data description is refused and no float item exists.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4979NESTEDB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-LONG VALUE 0.1.
       01 M PIC 9V9(20) VALUE 0.5.
       01 M2 PIC 9V9(20) VALUE 0.05.
       PROCEDURE DIVISION.
           DISPLAY "V5 " FUNCTION VARIANCE (FUNCTION MAX (F M2) M)
           STOP RUN.
       END PROGRAM PB4979NESTEDB.
      *>--- test
      *> id: pb257_variance_eae_native
      *> rules: [RV-15.98.4-1, 1989-RV-A.2.45.4-1, 1989-RV-A.2.45.4-2, 1989-RV-A.2.45.4-3]
      *> accept: [85]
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
      *> approximation latitude does not soften the first two values.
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
           COMPUTE VA2 = FUNCTION VARIANCE(1, 3)
           MOVE VA2 TO VA2-E
           DISPLAY "VA2=" VA2-E
           COMPUTE VA3 = FUNCTION VARIANCE(1, 2, 3)
           MOVE VA3 TO VA3-E
           DISPLAY "VA3=" VA3-E
           COMPUTE SD2 = FUNCTION STANDARD-DEVIATION(1, 3)
           MOVE SD2 TO SD2-E
           DISPLAY "SD2=" SD2-E
           EXIT PROGRAM.
       END PROGRAM PB257VARNAT.
      *>--- test
      *> id: pb4111_variance_family_standard_decimal
      *> rules: [RV-15.98.4-1, RV-15.86.4-1, RV-15.74.4-1]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4111: the STANDARD-DECIMAL twin of
      *> pb4111_variance_family_exact_native. Under a standard
      *> arithmetic mode the 34-digit evaluation IS the value, so the
      *> native exact bodies must not reach here.
      *> ISO 15.4.1 1): "the returned value shall equal the value of
      *> the equivalent arithmetic expression." (cite.py: OK
      *> 15.4.1). ISO 8.8.1.5.2 1): "If the operand value cannot be
      *> expressed exactly in an SDIDI, the value is rounded
      *> according to the rules in 11.9.11, INTERMEDIATE ROUNDING
      *> clause." (cite.py: OK 8.8.1.5.2); 11.9.11.2 3) a): "If the
      *> INTERMEDIATE ROUNDING clause is not specified, the
      *> NEAREST-AWAY-FROM-ZERO phrase is implied." (cite.py: OK).
      *> The FUNCTION MEAN inside 15.98.4 1) is itself an SDIDI.
      *>
      *> EXPECTED VALUES, DERIVED (BIG = 10**18 - 1, K3 = 999,
      *> A = 10**30):
      *>   W, I: BIG * BIG is 36 digits and rounds to 34, so
      *>      BIG * BIG * K3 and BIG * BIG * K3 - 1 are one SDIDI, as
      *>      are BIG * BIG and BIG * BIG - 1: VARIANCE 0, SD 0, and
      *>      PRESENT-VALUE at rate 0 sums P and -P: 0.
      *>   T: 10**33 and 10**33 + 1 are exact (34 digits); their
      *>      mean 10**33 + 0.5 rounds away from zero to 10**33 + 1,
      *>      deviations -1 and 0: VARIANCE 0.5, SD sqrt(0.5) =
      *>      0.70710678118654752440084436... truncated by COMPUTE at
      *>      22 places. PRESENT-VALUE (3, 10**33 + 1, -4 * 10**33):
      *>      the first term 250000000000000000000000000000000.25
      *>      rounds at 34 digits to ...000.3, the second is exact
      *>      -2.5 * 10**32: 0.3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4111VARSTD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(18) VALUE 999999999999999999.
       01 K3  PIC 999 VALUE 999.
       01 A   PIC 9(31) VALUE 1000000000000000000000000000000.
       01 RV  PIC S9(9)V9(22).
       PROCEDURE DIVISION.
           COMPUTE RV = FUNCTION VARIANCE (BIG * BIG * K3,
                                           BIG * BIG * K3 - 1)
           DISPLAY "W-VAR " RV
           COMPUTE RV = FUNCTION STANDARD-DEVIATION (BIG * BIG * K3,
                                           BIG * BIG * K3 - 1)
           DISPLAY "W-SD  " RV
           COMPUTE RV = FUNCTION PRESENT-VALUE (0, BIG * BIG * K3,
                                           1 - BIG * BIG * K3)
           DISPLAY "W-PV  " RV
           COMPUTE RV = FUNCTION VARIANCE (BIG * BIG, BIG * BIG - 1)
           DISPLAY "I-VAR " RV
           COMPUTE RV = FUNCTION STANDARD-DEVIATION (BIG * BIG,
                                                     BIG * BIG - 1)
           DISPLAY "I-SD  " RV
           COMPUTE RV = FUNCTION PRESENT-VALUE (0, BIG * BIG,
                                                1 - BIG * BIG)
           DISPLAY "I-PV  " RV
           COMPUTE RV = FUNCTION VARIANCE (A * 1000, A * 1000 + 1)
           DISPLAY "T-VAR " RV
           COMPUTE RV = FUNCTION STANDARD-DEVIATION (A * 1000,
                                                     A * 1000 + 1)
           DISPLAY "T-SD  " RV
           COMPUTE RV = FUNCTION PRESENT-VALUE (3, A * 1000 + 1,
                                                -4 * A * 1000)
           DISPLAY "T-PV  " RV
           GOBACK.
       END PROGRAM PB4111VARSTD.
      *>--- test
      *> id: pb4111_variance_family_exact_native
      *> rules: [RV-15.98.4-1, RV-15.86.4-1, RV-15.74.4-1, DOC-A.1-123]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4111 (docs/CONFORMANCE.md DOC-A.1-123): under NATIVE
      *> arithmetic VARIANCE, STANDARD-DEVIATION and PRESENT-VALUE
      *> return the EXACT value of their equivalent arithmetic
      *> expression, rounded once. They used to evaluate it on 34
      *> digits: each argument as its SDIDI image and a 34-digit mean
      *> or term quotient.
      *> ISO 15.4.1: "When native arithmetic is in effect and an
      *> equivalent arithmetic expression is specified, the value
      *> returned is an implementor-defined approximation of the
      *> value of that expression." (cite.py: OK 15.4.1). ISO
      *> 8.8.1.3 leaves the method to the implementor (cite.py: OK
      *> 8.8.1.3), so CLAUDE.md rule 1 makes GnuCOBOL 3.2.0 the
      *> answer: it evaluates the three from the exact arguments.
      *> 15.98.4 1): the mean of the squared deviations from FUNCTION
      *> MEAN, "where argument-list is the argument-1 list for the
      *> VARIANCE function itself"; 15.86.4 1): "(FUNCTION SQRT
      *> (FUNCTION VARIANCE (argument-list)))"; 15.74.4 1) b):
      *> "(argument-21 / (1 + argument-1) + argument-22 / (1 +
      *> argument-1) ** 2)" (each cite.py: OK).
      *>
      *> EXPECTED VALUES, DERIVED (Python fractions.Fraction):
      *>   BIG = 10**18 - 1, K3 = 999, A = 10**30.
      *>   W: P = BIG * BIG * K3 has 39 digits (the exact wide form).
      *>      mean P - 0.5, deviations +-0.5: VARIANCE 0.25, SD 0.5;
      *>      PRESENT-VALUE at rate 0 is P + (1 - P) = 1. The image
      *>      gave VARIANCE 10**10 (shown 0 here: RV's integer part
      *>      keeps 9 digits), SD 100000 and PV 0.
      *>   I: BIG * BIG has 36 digits (inside Int128). The same
      *>      values; the 34-digit body gave 0.5, 0.7071... and 0.
      *>   T: A * 1000 = 10**33 has 34 digits, lifted exactly. The
      *>      mean 10**33 + 0.5 needs 35 digits, so the 34-digit mean
      *>      was 10**33 + 1 and VARIANCE 0.5; the value is 0.25 (SD
      *>      0.5). PRESENT-VALUE (3, 10**33 + 1, -4 * 10**33) is
      *>      (10**33 + 1) / 4 - 4 * 10**33 / 16 = 0.25 exactly; the
      *>      34-digit term (10**33 + 1) / 4 rounded to ...0.3.
      *> Each value is exact in the receiver, so the returned-value
      *> carrier cannot change the expected output. The
      *> STANDARD-DECIMAL twin is
      *> pb4111_variance_family_standard_decimal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4111VARNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(18) VALUE 999999999999999999.
       01 K3  PIC 999 VALUE 999.
       01 A   PIC 9(31) VALUE 1000000000000000000000000000000.
       01 RV  PIC S9(9)V9(22).
       PROCEDURE DIVISION.
           COMPUTE RV = FUNCTION VARIANCE (BIG * BIG * K3,
                                           BIG * BIG * K3 - 1)
           DISPLAY "W-VAR " RV
           COMPUTE RV = FUNCTION STANDARD-DEVIATION (BIG * BIG * K3,
                                           BIG * BIG * K3 - 1)
           DISPLAY "W-SD  " RV
           COMPUTE RV = FUNCTION PRESENT-VALUE (0, BIG * BIG * K3,
                                           1 - BIG * BIG * K3)
           DISPLAY "W-PV  " RV
           COMPUTE RV = FUNCTION VARIANCE (BIG * BIG, BIG * BIG - 1)
           DISPLAY "I-VAR " RV
           COMPUTE RV = FUNCTION STANDARD-DEVIATION (BIG * BIG,
                                                     BIG * BIG - 1)
           DISPLAY "I-SD  " RV
           COMPUTE RV = FUNCTION PRESENT-VALUE (0, BIG * BIG,
                                                1 - BIG * BIG)
           DISPLAY "I-PV  " RV
           COMPUTE RV = FUNCTION VARIANCE (A * 1000, A * 1000 + 1)
           DISPLAY "T-VAR " RV
           COMPUTE RV = FUNCTION STANDARD-DEVIATION (A * 1000,
                                                     A * 1000 + 1)
           DISPLAY "T-SD  " RV
           COMPUTE RV = FUNCTION PRESENT-VALUE (3, A * 1000 + 1,
                                                -4 * A * 1000)
           DISPLAY "T-PV  " RV
           GOBACK.
       END PROGRAM PB4111VARNAT.
      *>--- test
      *> id: pb4979_functions_over_a_nested_selection_of_a_float_are_binary64
      *> rules: [RV-15.98.4-1, RV-15.86.4-1, RV-15.74.4-1, RV-15.9.4-1, GR-14.9.12.4-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4979: MAX and MIN return "the content of the argument" they select (ISO 15.59.4 1)), so a nested
      *> selection that selected a float item returns that binary64, and a function of it whose value is
      *> "an implementor-defined approximation of the value of that expression" (15.4.1; docs/CONFORMANCE.md
      *> DOC-A.1-92b) is evaluated in binary64 exactly as it is for the float item written directly. Which argument
      *> the nested call selects is a run-time fact. VARIANCE, STANDARD-DEVIATION, PRESENT-VALUE and ANNUITY took
      *> the exact decimal of the float's 55-place expansion (VARIANCE 0.03999999999999999889), and DIVIDE ... REMAINDER
      *> truncated the exact quotient 4.99999999999999972244 to 4.99999 where the binary64 quotient 5.0 truncates to 5.00000,
      *> leaving the remainder 0.00000099999999991773 where F * 5.00000 is exactly M.
      *> F = the double of 0.1, M2 = 0.05, M = 0.5, N = 3; MAX (F M2) selects F; MAX (M F) selects M.
      *> Values by Python floats (R and Q are truncated at 20 places, the approximation landing by its shortest decimal):
      *>   V1  VARIANCE (0.1 0.5) = 0.04;  V2  STANDARD-DEVIATION = sqrt (0.04) = 0.2
      *>   V3  PRESENT-VALUE (M; F, M) = 0.1 / 1.5 + 0.5 / 1.5 ** 2 = 0.28888888888888886
      *>   V4  ANNUITY (MAX (F M2) N) = ANNUITY (F N): equal, not the exact rate's annuity (differs in the 17th digit)
      *>   V5  DISPLAY of the variance: the shortest decimal, 0.04
      *>   V6  MAX (M F) selects M, so VARIANCE (M M2) is the exact 0.050625 (mean .275, deviations .225 and -.225)
      *>   D1  DIVIDE M BY MAX (F M2): the binary64 quotient 0.5 / 0.1 = 5.0, subsidiary quotient 5.00000, and the
      *>       remainder 0.5 - 5.00000 * 0.1 = 0 in binary64; D2 is the same for the float item itself
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4979NESTED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-LONG VALUE 0.1.
       01 M PIC 9V9(20) VALUE 0.5.
       01 M2 PIC 9V9(20) VALUE 0.05.
       01 N PIC 9 VALUE 3.
       01 Q PIC S9(3)V9(20).
       01 FQ PIC S9V9(5).
       01 FR PIC S9V9(20).
       PROCEDURE DIVISION.
           COMPUTE Q = FUNCTION VARIANCE (FUNCTION MAX (F M2) M)
           DISPLAY "V1 " Q
           COMPUTE Q = FUNCTION STANDARD-DEVIATION
               (FUNCTION MAX (F M2) M)
           DISPLAY "V2 " Q
           COMPUTE Q = FUNCTION PRESENT-VALUE
               (M FUNCTION MAX (F M2) M)
           DISPLAY "V3 " Q
           IF FUNCTION ANNUITY (FUNCTION MAX (F M2) N)
               = FUNCTION ANNUITY (F N)
               DISPLAY "V4 EQ"
           ELSE
               DISPLAY "V4 NE"
           END-IF
           DISPLAY "V5 " FUNCTION VARIANCE (FUNCTION MAX (F M2) M)
           COMPUTE Q = FUNCTION VARIANCE (FUNCTION MAX (M F) M2)
           DISPLAY "V6 " Q
           DIVIDE M BY FUNCTION MAX (F M2) GIVING FQ REMAINDER FR
           DISPLAY "D1 " FQ " " FR
           DIVIDE M BY F GIVING FQ REMAINDER FR
           DISPLAY "D2 " FQ " " FR
           GOBACK.
       END PROGRAM PB4979NESTED.
