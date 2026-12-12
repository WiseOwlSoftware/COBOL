      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5891_argument_float_receiver
      *> rules: [AR-15.3-6]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5891 review R3-1 - a function's argument is
      *> evaluated as an expression of its own, never on the binary64
      *> lane of a floating-point resultant.
      *>
      *> §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value
      *> or an integer data item shall be specified".
      *> (Y * 100 - X * 10.25) * 4 is exactly
      *> 410000000000000000000000000000041 natively, so MOD (..., 1000)
      *> is 41 whatever the resultant: 41 is held exactly by the COMP-2
      *> F and moved to E PIC 9(4) (F 0041), as to R (R 0041). Before
      *> the fix the COMP-2 resultant took the argument onto binary64
      *> and stored 672.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5891J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X  PIC 9(31) VALUE 9999999999999999999999999999999.
       01  Y  PIC 9(31) VALUE 2050000000000000000000000000000.
       01  R  PIC 9(4).
       01  F  COMP-2.
       01  E  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD ((Y * 100 - (X * 10.25)) * 4,
               1000).
           DISPLAY "R " R.
           COMPUTE F = FUNCTION MOD ((Y * 100 - (X * 10.25)) * 4,
               1000).
           MOVE F TO E.
           DISPLAY "F " E.
           GOBACK.
       END PROGRAM PB5891J.
      *>--- test
      *> id: pb5891_argument_receiver_scale
      *> rules: [AR-15.3-6]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5891 review R5-1 - a function's argument is still
      *> evaluated at the receiver's scale: a nested quotient in it
      *> keeps the receiver's fraction digits and the guard digits
      *> (numeric design D2, CobolNum.NestedQuotientScale), so A / 3
      *> into PIC 9V9(17) keeps all 17 places. EXPECTED: the values
      *> main (cdc9601608, before this branch) prints, the reviewer's
      *> program s0 (r5/runs-main/s0-001): with A = 7, ABS (A / 3) is
      *> 2.33333333333333333 (lines 2, 3, 6, 14), and every other
      *> line as there. Rendering the arguments at scale 0 (the
      *> withdrawn ruling R4-1) printed 2.33333333333333000.
      *> Line 15 (kb/Work PB5893 review R4-1, the coordinator's ruling):
      *> under COMP-2 F2 the argument A / 3 keeps significance, the
      *> SDIDI quotient 2.333...3 (34 digits), an approximation, and
      *> ABS's value lands by round-to-nearest-even, the double nearest
      *> 7/3, 2.3333333333333335, main's value. (An exact fixed-point
      *> value lands by truncation without ROUNDED: COMPUTE F2 = R with
      *> R = 2.333...3 prints 2.333333333333333; kb/Work PB5893's dated
      *> evidence file.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 7.
       01 X PIC 9(3) VALUE 12.
       01 RR PIC 9V9(17).
       01 R6 PIC 9(3)V9(6).
       01 R9 PIC 9(18).
       01 F2 COMP-2.
       PROCEDURE DIVISION.
       P0.
           COMPUTE RR = FUNCTION SQRT (1 / 3)
           DISPLAY "1 " RR
           COMPUTE RR = FUNCTION ABS (A / 3)
           DISPLAY "2 " RR
           COMPUTE RR ROUNDED = FUNCTION ABS (A / 3)
           DISPLAY "3 " RR
           COMPUTE R6 = FUNCTION MAX (A / 3, 1)
           DISPLAY "4 " R6
           COMPUTE R6 ROUNDED = FUNCTION SQRT (A * 10.25)
           DISPLAY "5 " R6
           COMPUTE RR = FUNCTION ABS (A / 3) + 0
           DISPLAY "6 " RR
           COMPUTE R6 = FUNCTION MOD (X * 10.25 * 4, 7)
           DISPLAY "7 " R6
           COMPUTE R6 ROUNDED = FUNCTION MOD (X * 10.25 * 4, 7) / 3
           DISPLAY "8 " R6
           COMPUTE RR = FUNCTION ABS (A / 3 / 7)
           DISPLAY "9 " RR
           COMPUTE R6 = FUNCTION ABS (A * 1.5 / 4)
           DISPLAY "10 " R6
           COMPUTE RR = FUNCTION MEAN (A / 3, 1)
           DISPLAY "11 " RR
           COMPUTE RR = FUNCTION ANNUITY (A / 300, 3)
           DISPLAY "12 " RR
           COMPUTE RR = FUNCTION INTEGER-PART (A / 3 * 1000) / 1000
           DISPLAY "13 " RR
           MOVE FUNCTION ABS (A / 3) TO RR
           DISPLAY "14 " RR
           COMPUTE F2 = FUNCTION ABS (A / 3)
           DISPLAY "15 " F2
           GOBACK.
       END PROGRAM S0.
      *>--- test
      *> id: pb5891_native_exact_lane
      *> rules: [AR-15.3-6]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5891 review R1-3 - the twin of
      *> pb5891-sdidi-lane-identity without the SQRT pair: every
      *> operation is on the native Int128 or exact lane, which keeps
      *> every digit, so the argument is an integer and admitted.
      *>
      *> §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value
      *> or an integer data item shall be specified".
      *> EXPECTED: Y * 100 = 205000...0 (33 digits), X * 10.25 =
      *> 102499999999999999999999999999989.75, their difference
      *> 102500000000000000000000000000010.25, times 4
      *> 410000000000000000000000000000041, and MOD (..., 1000) is
      *> 41 (§2023:15.64.4 RV1): R PIC 9(4) shows 0041.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5891D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X  PIC 9(31) VALUE 9999999999999999999999999999999.
       01  Y  PIC 9(31) VALUE 2050000000000000000000000000000.
       01  R  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD ((Y * 100 - (X * 10.25)) * 4,
               1000).
           DISPLAY R.
           GOBACK.
       END PROGRAM PB5891D.
      *>--- test
      *> id: pb5891_p_scaled_exponent
      *> rules: [AR-15.3-6]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5891 review R2-2 (a wrong answer on main before
      *> it) - a power whose exponent is an integer BY VALUE is the
      *> exact power, whatever scale its carrier is written at.
      *>
      *> §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value
      *> or an integer data item shall be specified". U PIC 99P
      *> VALUE 40 holds the integer 40 (its digit 4 times ten), so
      *> 3 ** U is the integer 3 ** 40 = 12157665459056928801, and
      *> FUNCTION MOD (3 ** U, 1000) is 801 (§2023:15.64.4 RV1).
      *> Before the fix the code generator asked for a scale-0
      *> exponent, took the binary64 approximation for the P-scaled
      *> one, stored 12157665459056929000 and gave MOD 768.
      *> EXPECTED: W1 and W2 12157665459056928801 (U and its
      *> unscaled twin V PIC 999 VALUE 40), A and B 0801.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5891F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U  PIC 99P VALUE 40.
       01  V  PIC 999 VALUE 40.
       01  W  PIC 9(20).
       01  R  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W = 3 ** U.
           DISPLAY "W1 " W.
           COMPUTE W = 3 ** V.
           DISPLAY "W2 " W.
           COMPUTE R = FUNCTION MOD (3 ** U, 1000).
           DISPLAY "A " R.
           COMPUTE R = FUNCTION MOD (3 ** V, 1000).
           DISPLAY "B " R.
           GOBACK.
       END PROGRAM PB5891F.
      *>--- test
      *> id: pb5891_scaled_product_exponent
      *> rules: [AR-15.3-6]
      *> accept: [85, 2014, 2023]
      *>---
      *> kb/Work PB5891 review R3-1 - an exponent that is a product
      *> of a scaled and a P-scaled item has scale 0, so it is an
      *> integer by its carrier and the power is exact.
      *>
      *> §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value
      *> or an integer data item shall be specified".
      *> K PIC 9V9 (scale 1) times PZ PIC 9P (scale -1) is carried
      *> at scale 0. EXPECTED, with K = 0.5 and PZ = 20: K * PZ = 10,
      *> 1 ** 10 = 1 (Z    1); MOD (1 + 4, 10) = 5 (Y    5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5891I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K   PIC 9V9 VALUE 0.5.
       01  PZ  PIC 9P VALUE 20.
       01  R   PIC 9(4).
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = 1 ** (K * PZ).
           MOVE R TO R-E
           DISPLAY "Z " R-E.
           COMPUTE R = FUNCTION MOD (1 ** (K * PZ) + 4, 10).
           MOVE R TO R-E
           DISPLAY "Y " R-E.
           EXIT PROGRAM.
       END PROGRAM PB5891I.
      *>--- test
      *> id: pb5891_standard_decimal_identity
      *> rules: [AR-15.3-6]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5891 - under ARITHMETIC IS STANDARD-DECIMAL the
      *> same pure term cancels exactly, so an argument that is an
      *> integer by that cancellation is admitted.
      *>
      *> §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value
      *> or an integer data item shall be specified". Every
      *> intermediate is a standard-decimal intermediate data item
      *> of 34 significant digits (§2023:8.8.1.5.2). SQRT (N) is
      *> one value at both references, so SQRT (N) - SQRT (N) is
      *> exactly 0 and 0 * SQRT (N) is exactly 0, whatever digits
      *> SQRT (N) has; N * (N + 1) / 2 needs at most 5 digits.
      *> EXPECTED, with N = 7: MOD (5, 7) = 5 twice (SQID, SQZR);
      *> N * (N + 1) / 2 = 28, MOD (28, 10) = 8 (TRI).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5891B.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 99 VALUE 7.
       01  R   PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD
               (FUNCTION SQRT (N) - FUNCTION SQRT (N) + 5, 7).
           DISPLAY "SQID " R.
           COMPUTE R = FUNCTION MOD (0 * FUNCTION SQRT (N) + 5, 7).
           DISPLAY "SQZR " R.
           COMPUTE R = FUNCTION MOD (N * (N + 1) / 2, 10).
           DISPLAY "TRI " R.
           GOBACK.
       END PROGRAM PB5891B.
      *>--- test
      *> id: pb5907-zero-factor-integer-argument-standard-decimal
      *> rules: [AR-15.3-6]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5907 - §2023:15.3 AR6 makes an argument's integer-ness a
      *>   property of its value, so the ARITHMETIC clause cannot change
      *>   a verdict on it. 0 * FUNCTION SQRT (N) + 5 and 0 * F + 5 (F
      *>   COMP-2) are 5 for every valuation, an integer, so
      *>   FUNCTION MOD (arg, 3) is legal under ARITHMETIC IS
      *>   STANDARD-DECIMAL as it is natively. MOD (5, 3) = 2 each time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5907ZF.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 2.
       01  F COMP-2 VALUE 2.
       01  R PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION MOD (0 * FUNCTION SQRT (N) + 5, 3).
           DISPLAY R.
           COMPUTE R = FUNCTION MOD (0 * F + 5, 3).
           DISPLAY R.
           GOBACK.
       END PROGRAM PB5907ZF.
      *>--- test
      *> id: pb5891-not-integer-valued
      *> rules: [AR-15.3-6, AR-15.36.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5891 - a polynomial argument that is not an integer
      *> for every value of its term is refused (COBOL1627) at every
      *> edition.
      *>
      *> §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value
      *> or an integer data item shall be specified"; §1989:A.2.2
      *> AR4 (cite.py --check): "An arithmetic expression which
      *> will always result in an integer value must be specified".
      *> The screen decides exactly (kb/Work PB5891): the argument's
      *> value is a polynomial in its terms, admitted only when every
      *> intermediate is exact and the polynomial is an integer for
      *> every value of its terms.
      *> N * (N + 1) / 3 is 2/3 at N = 1, a value with no finite
      *> decimal, so the arithmetic does not compute the quotient
      *> exactly and it is not always an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5891A1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 99 VALUE 2.
       01  R  PIC S9(18).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION FACTORIAL (N * (N + 1) / 3).
           STOP RUN.
      *>--- test
      *> id: pb5891-table-subscripts
      *> rules: [AR-15.3-6, AR-15.36.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5891 - two elements of a table are two terms: T (1)
      *> - T (2) over a scaled element is not an integer (COBOL1627).
      *>
      *> §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value
      *> or an integer data item shall be specified"; §1989:A.2.2
      *> AR4 (cite.py --check): "An arithmetic expression which
      *> will always result in an integer value must be specified".
      *> The screen decides exactly (kb/Work PB5891): the argument's
      *> value is a polynomial in its terms, admitted only when every
      *> intermediate is exact and the polynomial is an integer for
      *> every value of its terms.
      *> T (1) - T (2) is 0.1 at T (1) = 0.1 and T (2) = 0. The
      *> screen before kb/Work PB5891 keyed an item by its
      *> description and cancelled the two elements.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5891A4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB.
           05  T  PIC 9V9 OCCURS 2 TIMES.
       01  R  PIC S9(18).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0.5 TO T (1).
           MOVE 0.5 TO T (2).
           COMPUTE R = FUNCTION FACTORIAL (T (1) - T (2) + 1).
           STOP RUN.
      *>--- test
      *> id: pb5891_polynomial_integer_arguments
      *> rules: [AR-15.3-6, AR-15.36.3-1, AR-15.64.3-1, AR-15.75.3-2, AR-15.15.3-1]
      *> accept: [85, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5891 - an integer argument that is an integer by
      *> its value, not by the shape of its terms, is legal source
      *> and is admitted at every edition.
      *>
      *> §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value
      *> or an integer data item shall be specified"; §1989:A.2.2
      *> AR4 (cite.py --check): "An arithmetic expression which
      *> will always result in an integer value must be specified".
      *> The rule sets no method of proof. N * (N + 1) is a product
      *> of two consecutive integers, so it is even and N * (N + 1)
      *> / 2 is an integer for every N; N * (N - 1) / 2 likewise;
      *> N * (N + 1) * (N + 2) is a multiple of 6. SQRT (N) - SQRT
      *> (N) + 5 and 0 * SQRT (N) + 5 are the constant 5.
      *> EXPECTED, with N = 3: N * (N + 1) / 2 = 6, FACTORIAL (6) =
      *> 720 (FTRI); MOD (6, 4) = 2 (MTRI); N * (N - 1) / 2 + 65 =
      *> 68, CHAR (68) is the 68th character of the native
      *> collating sequence, "C" (CTRI); RANDOM (6) is a value of
      *> at least 0 and less than 1 (RTRI OK); N * (N + 1) * (N + 2)
      *> / 6 = 10, FACTORIAL (10) = 3628800 (FTET); MOD (5, 7) = 5
      *> twice (SQID, SQZR). The first four are the refuter's forms
      *> of kb/Work PB5891 (slice 1985-247). Review R1-1: T (I) read
      *> twice is one term, so with I = 2 and T (2) = 3, T (I) *
      *> (T (I) + 1) / 2 = 6 and FACTORIAL (6) = 720 (TTRI).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5891A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 99 VALUE 3.
       01  R   PIC 9(18).
       01  RS  PIC S9(18) SIGN LEADING SEPARATE.
       01  C   PIC X.
       01  F   PIC 9V9(8).
       01  TB.
           05  T   PIC 99 OCCURS 3 TIMES.
       01  I   PIC 9 VALUE 2.
       01  R-E PIC ZZZZZZZZZZZZZZZZZ9.
       01  RS-E PIC +999999999999999999.
       01  F-E PIC Z9.99999999.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = FUNCTION FACTORIAL (N * (N + 1) / 2).
           MOVE R TO R-E
           DISPLAY "FTRI " R-E.
           COMPUTE RS = FUNCTION MOD (N * (N + 1) / 2, 4).
           MOVE RS TO RS-E
           DISPLAY "MTRI " RS-E.
           MOVE FUNCTION CHAR (N * (N - 1) / 2 + 65) TO C.
           DISPLAY "CTRI " C.
           COMPUTE F = FUNCTION RANDOM (N * (N + 1) / 2).
           IF F < 1
               DISPLAY "RTRI OK"
           ELSE
               MOVE F TO F-E
               DISPLAY "RTRI " F-E.
           COMPUTE R = FUNCTION FACTORIAL
               (N * (N + 1) * (N + 2) / 6).
           MOVE R TO R-E
           DISPLAY "FTET " R-E.
           COMPUTE R = FUNCTION MOD
               (FUNCTION SQRT (N) - FUNCTION SQRT (N) + 5, 7).
           MOVE R TO R-E
           DISPLAY "SQID " R-E.
           COMPUTE R = FUNCTION MOD (0 * FUNCTION SQRT (N) + 5, 7).
           MOVE R TO R-E
           DISPLAY "SQZR " R-E.
           MOVE 3 TO T (2).
           COMPUTE R = FUNCTION FACTORIAL (T (I) * (T (I) + 1) / 2).
           MOVE R TO R-E
           DISPLAY "TTRI " R-E.
           EXIT PROGRAM.
       END PROGRAM PB5891A.
      *>--- test
      *> id: pb5886-product-quotient
      *> rules: [AR-15.3-6, AR-15.64.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5886 - an integer argument the type 6 screen
      *> does not show to be always an integer is refused
      *> (COBOL1627) at every edition.
      *>
      *> §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value
      *> or an integer data item shall be specified"; §1989:A.2.2
      *> AR4 (cite.py --check): "An arithmetic expression which
      *> will always result in an integer value must be specified".
      *> The screen fails closed and decides exactly (kb/Work
      *> PB5886, PB5891): the argument's value is a polynomial in
      *> its terms (a quotient by a nonzero literal is the product
      *> by its reciprocal; a function is a term, of the type its
      *> definition gives for its arguments), and it is admitted
      *> only when every intermediate is exact and the polynomial is
      *> an integer for every value of its terms.
      *> N * N * N / 2 is 0.5 at N = 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5886D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 9 VALUE 1.
       01  R  PIC S9(18).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD (N * N * N / 2, 7).
           STOP RUN.
      *>--- test
      *> id: pb5889_run_time_check_85
      *> rules: [AR-15.3-6, AR-15.64.3-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5889 - at COBOL-85 an integer argument the screen
      *> neither proves nor refutes is accepted, and a value that is
      *> not an integer at run time terminates the run unit.
      *>
      *> §1989:A.2.2 AR4 (cite.py --check): "An arithmetic
      *> expression which will always result in an integer value
      *> must be specified". FUNCTION ORD (A) / 2 is an integer for
      *> some values of A and not for others; the screen does not
      *> know ORD's values, so it names no counterexample and the
      *> program is accepted. The 1985 text has no exception
      *> conditions: a program that violates a rule has undefined
      *> results (§1985:I.1.6 "The results of violating the formats
      *> or rules of Standard COBOL are undefined"), and the
      *> Correction Amendment's clarification "allows an
      *> implementation of amended third Standard COBOL to terminate
      *> processing" (§1993:p.B-46). The run unit is terminated with
      *> a message naming the function, the argument and the value
      *> (docs/conformance D-INTEGER-ARGUMENT-SCREEN).
      *> EXPECTED: ORD ("A") is 66 in the native collating sequence,
      *> so the first argument is 33 and MOD (33, 7) = 5 (INTEGER
      *> 5); then ORD ("B") / 2 is 33.5, the run ends after BEFORE
      *> and AFTER is never shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5889T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC X VALUE "A".
       01  R  PIC 9(4).
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = FUNCTION MOD (FUNCTION ORD (A) / 2, 7).
           MOVE R TO R-E
           DISPLAY "INTEGER " R-E.
           MOVE "B" TO A.
           DISPLAY "BEFORE".
           COMPUTE R = FUNCTION MOD (FUNCTION ORD (A) / 2, 7).
           MOVE R TO R-E
           DISPLAY "AFTER " R-E.
           EXIT PROGRAM.
       END PROGRAM PB5889T.
