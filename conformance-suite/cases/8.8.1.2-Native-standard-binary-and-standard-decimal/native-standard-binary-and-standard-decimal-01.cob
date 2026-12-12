      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4569_native_integer_power_exact
      *> rules: [DOC-A.1-123, DOC-A.1-179, GR-8.8.1.2-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4569 (docs/CONFORMANCE.md DOC-A.1-123): under NATIVE
      *> arithmetic an integer base raised to an integer exponent is
      *> EXACT while the power's value fits the wide form's 77 digits,
      *> whatever the digit bound the compiler can prove for it. ISO
      *> 8.8.1.3: "Native arithmetic is an implementor-defined method
      *> of evaluating an arithmetic expression" and "The implementor
      *> shall specify techniques used for native arithmetic" (cite.py:
      *> OK 8.8.1.3), so CLAUDE.md rule 1 sends the choice to GnuCOBOL,
      *> whose run-time power is an exact mpz_pow_ui. The integer base
      *> used to fall back to binary64 past the Int128 carrier and keep
      *> 16 or 17 digits: 2 ** 130 showed 1361129467683754 followed by
      *> 24 zeros, and every consumer inherited the wrong operand.
      *> 15.4.1: "the characteristics and representation of the
      *> returned value are defined by the implementor" (cite.py: OK
      *> 15.4.1); ABS returns its argument's value (15.7.1).
      *> 8.8.1.2 6) a): a zero base needs an exponent above zero (kept).
      *>
      *> EXPECTED VALUES, DERIVED (Python integers): 2**130 =
      *> 1361129467683753853853498429727072845824 (40 digits);
      *> 2**100 = 1267650600228229401496703205376. 2**130 mod 7 = 2
      *> (2**3 = 1 mod 7, 130 = 3 * 43 + 1); 2**130 mod 1000 = 824;
      *> (-2)**131 mod 1000 = 352. B65 = 2**65,
      *> B64 = 2**64, B63 = 2**63, so B65 * B65 = 2**130 and
      *> B64 * B63 = 2**127.
      *>   A1/A2  ABS (2 ** 130) and ABS (X1 ** N): all 40 digits.
      *>   M4     MOD ((-2) ** 131, 1000) = 352 (a negative base).
      *>   M1/M2  MOD (2 ** 130, 7) = 2; MOD (2 ** 130, 1000) = 824.
      *>   M3     REM (X1 ** N, 1000) = 824.
      *>   I1     INTEGER (2 ** 130): the power itself.
      *>   E1     X1 ** N = B65 * B65 is TRUE.
      *>   C1     X1 ** N127 - B64 * B63 + 5 = 5 (2**127 cancels).
      *>   C2     (X1 ** N - B65 * B65) * 1000 + 42 = 42.
      *>   Q1     X1 ** N / X1 ** 30 = 2**100.
      *>   R1/R2  X3 ** NM1 = 1/3 = 0.333... to the 30 places of RQ,
      *>          for an integer base and for the 9V9 base alike.
      *>   P1/P2  -1 and 1 raised to 999999999999999999 return at once.
      *>   Z1     0 ** 0 is EC-SIZE-EXPONENTIATION (8.8.1.2 6 a).
      *> Why each leg can fail: a binary64 landing at any step keeps 16
      *> or 17 digits, so ABS ends in zeros, MOD answers 0 for 824 and
      *> 6 for 2, E1 is FALSE and C2 stores 146146501570272927154176042.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4569POWEXACT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X1    PIC 9 VALUE 2.
       01 X3    PIC 9 VALUE 3.
       01 X3S   PIC 9V9 VALUE 3.
       01 N     PIC 999 VALUE 130.
       01 N127  PIC 999 VALUE 127.
       01 NM1   PIC S9 VALUE -1.
       01 ONE   PIC 9 VALUE 1.
       01 MONE  PIC S9 VALUE -1.
       01 BIGN  PIC 9(18) VALUE 999999999999999999.
       01 B65   PIC 9(20) VALUE 36893488147419103232.
       01 B64   PIC 9(20) VALUE 18446744073709551616.
       01 B63   PIC 9(19) VALUE 9223372036854775808.
       01 ZERO0 PIC 9 VALUE 0.
       01 RM    PIC S9(5).
       01 I1    PIC S9(5).
       01 R31   PIC 9(31).
       01 S31   PIC S9(31).
       01 RQ    PIC 9V9(30).
       PROCEDURE DIVISION.
           DISPLAY "A1 " FUNCTION ABS (2 ** 130).
           DISPLAY "A2 " FUNCTION ABS (X1 ** N).
           DISPLAY "M4 " FUNCTION MOD ((-2) ** 131, 1000).
           DISPLAY "M1 " FUNCTION MOD (2 ** 130, 7).
           DISPLAY "M2 " FUNCTION MOD (2 ** 130, 1000).
           DISPLAY "M3 " FUNCTION REM (X1 ** N, 1000).
           DISPLAY "I1 " FUNCTION INTEGER (2 ** 130).
           IF X1 ** N = B65 * B65
               DISPLAY "E1 TRUE"
           ELSE
               DISPLAY "E1 FALSE".
           COMPUTE RM = X1 ** N127 - B64 * B63 + 5
               ON SIZE ERROR DISPLAY "C1 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "C1 " RM.
           COMPUTE S31 = (X1 ** N - B65 * B65) * 1000 + 42
               ON SIZE ERROR DISPLAY "C2 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "C2 " S31.
           COMPUTE R31 = X1 ** N / X1 ** 30
               ON SIZE ERROR DISPLAY "Q1 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "Q1 " R31.
           COMPUTE RQ = X3 ** NM1.
           DISPLAY "R1 " RQ.
           COMPUTE RQ = X3S ** NM1.
           DISPLAY "R2 " RQ.
           COMPUTE I1 = MONE ** BIGN.
           DISPLAY "P1 " I1.
           COMPUTE I1 = ONE ** BIGN.
           DISPLAY "P2 " I1.
           MOVE 7 TO I1.
           COMPUTE I1 = ZERO0 ** ZERO0
               ON SIZE ERROR DISPLAY "Z1 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "Z1 " I1.
           GOBACK.
       END PROGRAM PB4569POWEXACT.
      *>--- test
      *> id: pb4587_native_power_reduced_once
      *> rules: [DOC-A.1-123, DOC-A.1-179, GR-8.8.1.2-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4587 (docs/CONFORMANCE.md DOC-A.1-123): under NATIVE
      *> arithmetic a power past the 77-digit wide form is the EXACT
      *> power reduced ONCE, not a chain of products each reduced to 34
      *> digits. ISO 8.8.1.3: "Native arithmetic is an
      *> implementor-defined method of evaluating an arithmetic
      *> expression" (cite.py: OK 8.8.1.3) and 11.9.11.2 1): "the
      *> rounding rules that apply to intermediate data items are
      *> defined by the implementor" (OK), so CLAUDE.md rule 1 sends the
      *> choice to GnuCOBOL, whose cob_decimal_pow is an exact
      *> mpz_pow_ui at any size; 8.8.1.5.4 2) e)'s chain of rounded
      *> multiplications binds STANDARD-DECIMAL only. The receivers
      *> below hold at most 31 digit positions (13.18.40.3 14)), so a
      *> value reduced once is observably the exact power; the chain
      *> drifted 2 to 8 units in its 34th digit.
      *>
      *> EXPECTED VALUES, DERIVED (Python fractions, truncation unless
      *> ROUNDED, which is NEAREST-AWAY-FROM-ZERO by default,
      *> 14.7.4.3 2) and 4)):
      *>   L5/L5B  1.01 ** 119 into 9V9(30) = 3.267709796607589156313825958851
      *>           (the chain gave ...852), literal and data-item exponent
      *>   L6      1.01 ** 181 ROUNDED into 9V9(30) = 6.055759995109729203443854749876
      *>   L12     2.5 ** 100 / 2.5 ** 98 into 9V9(6) = 6.250000 (the chain 6.249999)
      *>   L7      3 ** 200 / 3 ** 199 into 9V9(6) = 3.000000
      *>   G14     1.09 ** 115 into 9(5)V9(26) = 20139.43410312256224348269189714
      *>   G15     1.08 ** 297 ROUNDED into 9(10)V9(21) = 8449974135.558113648519770897687
      *>   Q9      (A * B) ** 2 = (A * B) * (A * B): the square of a
      *>           40-digit product (79 digits) and the product of the
      *>           same two values are one value (EQ)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4587POWONCE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X25   PIC 9V9 VALUE 2.5.
       01 X3    PIC 9 VALUE 3.
       01 X101  PIC 9V99 VALUE 1.01.
       01 X109  PIC 9V99 VALUE 1.09.
       01 X108  PIC 9V99 VALUE 1.08.
       01 N98   PIC 999 VALUE 98.
       01 N100  PIC 999 VALUE 100.
       01 N115  PIC 999 VALUE 115.
       01 N119  PIC 999 VALUE 119.
       01 N199  PIC 999 VALUE 199.
       01 N200  PIC 999 VALUE 200.
       01 N297  PIC 999 VALUE 297.
       01 A     PIC 9(20) VALUE 85460336068819949348.
       01 B     PIC 9(20) VALUE 27482144350526720241.
       01 R30   PIC 9V9(30).
       01 R6    PIC 9V9(6).
       01 R26   PIC 9(5)V9(26).
       01 R21   PIC 9(10)V9(21).
       PROCEDURE DIVISION.
           COMPUTE R30 = 1.01 ** 119
           DISPLAY "L5  " R30
           COMPUTE R30 = X101 ** N119
           DISPLAY "L5B " R30
           COMPUTE R30 ROUNDED = 1.01 ** 181
           DISPLAY "L6  " R30
           COMPUTE R6 = 2.5 ** 100 / 2.5 ** 98
           DISPLAY "L12 " R6
           COMPUTE R6 = X25 ** N100 / X25 ** N98
           DISPLAY "L12B " R6
           COMPUTE R6 = X3 ** N200 / X3 ** N199
           DISPLAY "L7  " R6
           COMPUTE R26 = X109 ** N115
           DISPLAY "G14 " R26
           COMPUTE R21 ROUNDED = X108 ** N297
           DISPLAY "G15 " R21
           IF (A * B) ** 2 = (A * B) * (A * B)
               DISPLAY "Q9  EQ"
           ELSE
               DISPLAY "Q9  NE".
           GOBACK.
       END PROGRAM PB4587POWONCE.
      *>--- test
      *> id: pb4592_exact_past_the_wide_form
      *> rules: [DOC-A.1-123, DOC-A.1-179, GR-8.8.1.2-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4592, PB4729 (docs/CONFORMANCE.md DOC-A.1-123): under
      *> NATIVE arithmetic an intermediate past the 256-bit wide form
      *> (77 digits) is EXACT, as GnuCOBOL's arbitrary-precision
      *> cob_decimal is, and the owner decided so on 2026-11-04.
      *> ISO 8.8.1.3: "Native arithmetic is an implementor-defined
      *> method of evaluating an arithmetic expression" and "The
      *> implementor shall specify techniques used for native
      *> arithmetic" (cite.py: OK 8.8.1.3), 11.9.11.2 1): "the rounding
      *> rules that apply to intermediate data items are defined by the
      *> implementor" (OK), and 8.3.3.3.3 5): a floating-point literal's
      *> value is the algebraic product of its significand and a power
      *> of ten (OK), so 1.0E0 changes neither the mode nor a value.
      *> No ARITHMETIC clause means native arithmetic, so no
      *> standard-decimal rule rounds these intermediates to 34 digits
      *> (the twin pb4592_exact_past_the_wide_form_standard_decimal
      *> holds that side). 14.7.5 5) lets an implementor check a bounded
      *> intermediate range (OK); WiseOwl COBOL's is the SDIDI's,
      *> |value| < 10^6145.
      *>
      *> EXPECTED VALUES, DERIVED (Python integers): P = BIG * BIG * K3
      *> = 998999999999999998002000000000000000999 (39 digits), P*P has
      *> 78. P*P / P is the integer P, so every cancellation below is
      *> exact; (P + 1/2) ** 2 - P ** 2 = P + 1/4; P = 999 mod 1000, so
      *> P*P + 1 = 2 mod 1000. A = 10^19 + 1: A**4 has 77 digits and
      *> fits the 256-bit form although its digit BOUND is 80.
      *>   W1     (P * 1.0E0) ** 2 / P - P = 0       (was 99001)
      *>   W2     (P + 1.0E-50) - P at 4 places = 0.0000
      *>   E100   (P + 1.0E-100) - P at 4 places = 0.0000
      *>   PSQ    (P + 0.5E0) ** 2 - P ** 2 - P = 0.2500
      *>   ADDF/ADDI  (P*P + 1.0E0) - P*P and (P*P + 1) - P*P = 1
      *>   MOD/MODI   MOD (P*P + 1.0E0, 1000) and (P*P + 1, 1000) = 2
      *>   REL/RELI   P*P + 1.0E-50 > P*P and P*P + 1 > P*P are TRUE
      *>   SUMW   SUM (P*P, 1, -(P*P)) = 1
      *>   P8P7   P ** 8 / P ** 7 - P = 0
      *>   P40/P40F   (P ** 40 + 1) - P ** 40 = 1, also with 1.0E0
      *>   ABCD/ABCDF A*A*A*A + 1 - A*A*A*A = 1, also with * 1.0E0
      *> Why each leg can fail: a value past 77 digits kept as its
      *> 34-digit image leaves the image's rounding residue (99001,
      *> -999.0000) or loses the 1 and the 10^-50 altogether.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4592EXACT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(18) VALUE 999999999999999999.
       01 K3  PIC 999 VALUE 999.
       01 N8  PIC 99 VALUE 8.
       01 N7  PIC 99 VALUE 7.
       01 N40 PIC 99 VALUE 40.
       01 A   PIC 9(20) VALUE 10000000000000000001.
       01 R   PIC S9(9).
       01 RV  PIC S9(9)V9(4).
       PROCEDURE DIVISION.
           COMPUTE R = (BIG * BIG * K3 * 1.0E0) ** 2 / (BIG * BIG * K3)
                       - BIG * BIG * K3
           DISPLAY "W1    " R
           COMPUTE RV = (BIG * BIG * K3 + 1.0E-50) - BIG * BIG * K3
           DISPLAY "W2    " RV
           COMPUTE RV = (BIG * BIG * K3 + 1.0E-100) - BIG * BIG * K3
           DISPLAY "E100  " RV
           COMPUTE RV = (BIG * BIG * K3 + 0.5E0) ** 2
                       - (BIG * BIG * K3) ** 2 - BIG * BIG * K3
           DISPLAY "PSQ   " RV
           COMPUTE R = (BIG * BIG * K3 * BIG * BIG * K3 + 1.0E0)
                       - BIG * BIG * K3 * BIG * BIG * K3
           DISPLAY "ADDF  " R
           COMPUTE R = (BIG * BIG * K3 * BIG * BIG * K3 + 1)
                       - BIG * BIG * K3 * BIG * BIG * K3
           DISPLAY "ADDI  " R
           COMPUTE R = FUNCTION MOD (BIG * BIG * K3 * BIG * BIG * K3
                       + 1.0E0, 1000)
           DISPLAY "MOD   " R
           COMPUTE R = FUNCTION MOD (BIG * BIG * K3 * BIG * BIG * K3
                       + 1, 1000)
           DISPLAY "MODI  " R
           IF BIG * BIG * K3 * BIG * BIG * K3 + 1.0E-50
              > BIG * BIG * K3 * BIG * BIG * K3
              DISPLAY "REL   GT" ELSE DISPLAY "REL   NOT-GT".
           IF BIG * BIG * K3 * BIG * BIG * K3 + 1
              > BIG * BIG * K3 * BIG * BIG * K3
              DISPLAY "RELI  GT" ELSE DISPLAY "RELI  NOT-GT".
           COMPUTE R = FUNCTION SUM (BIG * BIG * K3 * BIG * BIG * K3,
                       1, - (BIG * BIG * K3 * BIG * BIG * K3))
           DISPLAY "SUMW  " R
           COMPUTE R = (BIG * BIG * K3) ** N8 / (BIG * BIG * K3) ** N7
                       - BIG * BIG * K3
           DISPLAY "P8P7  " R
           COMPUTE R = ((BIG * BIG * K3) ** N40 + 1)
                       - (BIG * BIG * K3) ** N40
           DISPLAY "P40   " R
           COMPUTE R = ((BIG * BIG * K3) ** N40 + 1.0E0)
                       - (BIG * BIG * K3) ** N40
           DISPLAY "P40F  " R
           COMPUTE R = A * A * A * A + 1 - A * A * A * A
           DISPLAY "ABCD  " R
           COMPUTE R = A * A * A * A * 1.0E0 + 1 - A * A * A * A
           DISPLAY "ABCDF " R
           GOBACK.
       END PROGRAM PB4592EXACT.
      *>--- test
      *> id: pb4575_wide_beside_sdidi_operand
      *> rules: [DOC-A.1-123, GR-8.8.1.2-1]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> Accepted from 2014 (kb/Work PB5613): a literal here has a significand of more than 31 digits or an exponent of four
      *> digits, which §2002:8.3.1.2.2.2 refuses at 2002 (31 digits, a maximum of three exponent digits).
      *> kb/Work PB4575 (docs/CONFORMANCE.md DOC-A.1-123): under NATIVE
      *> arithmetic an arithmetic expression in which an exact wide
      *> intermediate (a nested product of 39 to 77 digits) meets an
      *> operand the SDIDI carries (a floating-point literal, a power,
      *> a NUMVAL value) keeps every digit: the sum, difference,
      *> product and nested quotient are exact on the wide form at a
      *> scale only the run time knows (CobolExact), rounded once at
      *> the resultant and compared exactly by a relation. The wide
      *> value used to enter the SDIDI as its 34-digit round-to-odd
      *> image, so (P + 2.0E0) - P was 0 and IF P - 1 < 2.0E0 + P was
      *> false. ISO 8.8.1.3: "Native arithmetic is an
      *> implementor-defined method of evaluating an arithmetic
      *> expression" (cite.py: OK 8.8.1.3), and CLAUDE.md rule 1 makes
      *> GnuCOBOL the answer: its cob_decimal sum, difference and
      *> product are exact. 8.8.1.2 1): the parenthesized result "is
      *> treated as a single operand" (cite.py: OK 8.8.1.2). 8.8.4.2.4:
      *> "a comparison is made with respect to the algebraic value of
      *> the operands" (cite.py: OK 8.8.4.2.4).
      *>
      *> EXPECTED VALUES, DERIVED (Python integers): BIG = 10**18 - 1,
      *> K3 = 999, P = BIG * BIG * K3 =
      *> 998999999999999998002000000000000000999 (39 digits). Its
      *> round-to-odd 34-digit image is ...0000001 at exponent 5, i.e.
      *> 998999999999999998002000000000000100000.
      *>   EXPR  (P + 2.0E0) - P = 2 (the images answered 0).
      *>   MULTI the same into two receivers: 2 and 2.
      *>   NEG   -(P + 3.0E0) + P = -3.
      *>   MUL   P * 2.0E0 - P * 2 = 0.
      *>   POW   (P + N ** 3) - P = 8 for N = 2 (the power is an
      *>         SDIDI value whose precision only the run time knows).
      *>   FRAC  (P + 2.5E-1) - P = 0.25.
      *>   TRUNC (P + 0.5E0) - P = 0.5 into an integer: 0; ROUNDED
      *>         (NEAREST-AWAY-FROM-ZERO): 1. Each rounds the exact
      *>         value once, at the resultant.
      *>   QUOT  ((P + 1.5E0) - P) / 4 = 0.375 (a nested quotient).
      *>   QNUMV ((P + NUMVAL ("2.50")) - P) / 3 = 0.8333... ; at 4
      *>         places 0.8333.
      *>   DIVR  (P * 2.0E0) / 2.0E0 - P = 0 (the nested quotient is
      *>         the exact P at its working scale).
      *>   DIV7  (P + 2.0E0) / 7 * 7 - P: (P + 2) mod 7 = 2, so the
      *>         quotient truncated at its working scale (4 + 14
      *>         places) times 7 is P + 2 less a positive residue
      *>         below 7E-18: 1.9999 at 4 places, as 2 / 7 * 7 is
      *>         1.9999 (DOC-A.1-123's truncated nested quotient).
      *>   EXP40 (P * 1.0E40) / 1.0E40 - P = 0 (P * 10**40 is the
      *>         40-digit P * 10 at a negative scale, exactly).
      *>   MOD   MOD (P + 2.0E0, 1000): P + 2 ends ...001001, so 1.
      *>   SIZE  P + 2.0E0 into PIC S9(9) is a size error.
      *>   REL   P - 1 < 2.0E0 + P is true (the images were equal).
      *>   REL2  P < 9.989999999999999980020000000000001E38 is true:
      *>         the literal is P's round-to-odd image exactly, so the
      *>         images compared equal.
      *>   REL4  (P + 2.0E0) - P = 2 is true.
      *>   DISP  DISPLAY FUNCTION MAX (P + 2.0E0, 1) shows the selected
      *>         argument's every digit, P + 2 =
      *>         998999999999999998002000000000000001001.
      *> An exact base raised to an integer exponent, and the exact
      *> unary functions, keep every digit too (review findings R1-1,
      *> R1-2): the images cancelled only while the operation around
      *> them lowered its other operand to the same image.
      *>   POW1  (P) ** 1 - P = 0, POWX (P) ** ONE - P = 0 (ONE = 1, a
      *>         data-item exponent), POWS (P + 2.0E0) ** ONE - P = 2.
      *>   POWEQ (P) ** ONE = P is true.
      *>   INTW  INTEGER (P + 0.0E0) - P = 0; IFLR INTEGER (-P - 2.5E0)
      *>         + P = -3 (the floor of -P - 2.5 is -P - 3).
      *>   IPART INTEGER-PART (P + 2.5E0) - P = 2.
      *>   FPART FRACTION-PART (P + 2.5E0) = 0.5.
      *>   ABS   ABS (-P - 2.0E0) - P = 2.
      *>   SIGN  SIGN (P - (P + 1.0E-30)) = -1.
      *>   DINT  DISPLAY FUNCTION INTEGER (P + 2.0E0) shows P + 2 =
      *>         998999999999999998002000000000000001001, and MOVE of
      *>         it to PIC X(39) sends the same digits (MOVEA).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4575WIDESDIDI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(18) VALUE 999999999999999999.
       01 K3  PIC 999 VALUE 999.
       01 N   PIC 9 VALUE 2.
       01 ONE PIC 9 VALUE 1.
       01 A   PIC X(39).
       01 S   PIC S9(9).
       01 R   PIC -(9)9.
       01 R2  PIC -(9)9.
       01 H   PIC -(9)9.9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = (BIG * BIG * K3 + 2.0E0) - BIG * BIG * K3
           DISPLAY "EXPR  " R
           COMPUTE R R2 = (BIG * BIG * K3 + 2.0E0) - BIG * BIG * K3
           DISPLAY "MULTI " R " " R2
           COMPUTE R = -(BIG * BIG * K3 + 3.0E0) + BIG * BIG * K3
           DISPLAY "NEG   " R
           COMPUTE R = BIG * BIG * K3 * 2.0E0 - BIG * BIG * K3 * 2
           DISPLAY "MUL   " R
           COMPUTE R = (BIG * BIG * K3 + N ** 3) - BIG * BIG * K3
           DISPLAY "POW   " R
           COMPUTE H = (BIG * BIG * K3 + 2.5E-1) - BIG * BIG * K3
           DISPLAY "FRAC  " H
           COMPUTE R = (BIG * BIG * K3 + 0.5E0) - BIG * BIG * K3
           DISPLAY "TRUNC " R
           COMPUTE R ROUNDED = (BIG * BIG * K3 + 0.5E0)
                             - BIG * BIG * K3
           DISPLAY "ROUND " R
           COMPUTE H = ((BIG * BIG * K3 + 1.5E0) - BIG * BIG * K3) / 4
           DISPLAY "QUOT  " H
           COMPUTE H = ((BIG * BIG * K3 + FUNCTION NUMVAL ("2.50"))
                       - BIG * BIG * K3) / 3
           DISPLAY "QNUMV " H
           COMPUTE R = (BIG * BIG * K3 * 2.0E0) / 2.0E0
                     - BIG * BIG * K3
           DISPLAY "DIVR  " R
           COMPUTE H = (BIG * BIG * K3 + 2.0E0) / 7 * 7
                     - BIG * BIG * K3
           DISPLAY "DIV7  " H
           COMPUTE R = (BIG * BIG * K3 * 1.0E40) / 1.0E40
                     - BIG * BIG * K3
           DISPLAY "EXP40 " R
           COMPUTE R = FUNCTION MOD (BIG * BIG * K3 + 2.0E0, 1000)
           DISPLAY "MOD   " R
           COMPUTE S = BIG * BIG * K3 + 2.0E0
               ON SIZE ERROR DISPLAY "SIZE  ERROR"
               NOT ON SIZE ERROR DISPLAY "SIZE  NONE"
           END-COMPUTE
           IF BIG * BIG * K3 - 1 < 2.0E0 + BIG * BIG * K3
              DISPLAY "REL   LT"
           ELSE
              DISPLAY "REL   NOT-LT"
           END-IF
           IF BIG * BIG * K3 < 9.989999999999999980020000000000001E38
              DISPLAY "REL2  LT"
           ELSE
              DISPLAY "REL2  NOT-LT"
           END-IF
           IF (BIG * BIG * K3 + 2.0E0) - BIG * BIG * K3 = 2
              DISPLAY "REL4  EQ"
           ELSE
              DISPLAY "REL4  NE"
           END-IF
           DISPLAY "DISP  " FUNCTION MAX (BIG * BIG * K3 + 2.0E0, 1)
           COMPUTE R = (BIG * BIG * K3) ** 1 - BIG * BIG * K3
           DISPLAY "POW1  " R
           COMPUTE R = (BIG * BIG * K3) ** ONE - BIG * BIG * K3
           DISPLAY "POWX  " R
           COMPUTE R = (BIG * BIG * K3 + 2.0E0) ** ONE - BIG * BIG * K3
           DISPLAY "POWS  " R
           IF (BIG * BIG * K3) ** ONE = BIG * BIG * K3
              DISPLAY "POWEQ EQ"
           ELSE
              DISPLAY "POWEQ NE"
           END-IF
           COMPUTE R = FUNCTION INTEGER (BIG * BIG * K3 + 0.0E0)
                     - BIG * BIG * K3
           DISPLAY "INTW  " R
           COMPUTE R = FUNCTION INTEGER (- (BIG * BIG * K3) - 2.5E0)
                     + BIG * BIG * K3
           DISPLAY "IFLR  " R
           COMPUTE R = FUNCTION INTEGER-PART (BIG * BIG * K3 + 2.5E0)
                     - BIG * BIG * K3
           DISPLAY "IPART " R
           COMPUTE H = FUNCTION FRACTION-PART (BIG * BIG * K3 + 2.5E0)
           DISPLAY "FPART " H
           COMPUTE R = FUNCTION ABS (- (BIG * BIG * K3) - 2.0E0)
                     - BIG * BIG * K3
           DISPLAY "ABS   " R
           COMPUTE R = FUNCTION SIGN (BIG * BIG * K3
                     - (BIG * BIG * K3 + 1.0E-30))
           DISPLAY "SIGN  " R
           DISPLAY "DINT  " FUNCTION INTEGER (BIG * BIG * K3 + 2.0E0)
           MOVE FUNCTION INTEGER (BIG * BIG * K3 + 2.0E0) TO A
           DISPLAY "MOVEA " A
           GOBACK.
       END PROGRAM PB4575WIDESDIDI.
      *>--- test
      *> id: pb4575_wide_beside_sdidi_operand_85
      *> rules: [DOC-A.1-123, GR-8.8.1.2-1]
      *>---
      *> kb/Work PB4575: the expression lane of
      *> pb4575_wide_beside_sdidi_operand needs an operand the SDIDI
      *> carries beside the wide product, and its witness is a
      *> floating-point literal, which COBOL-2002 introduced (ISO
      *> 8.3.3.3.3; VCR row 7.37). Under --std 85 the program is
      *> refused at the literal, so the lane is never reached there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4575WIDESDIDI85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(18) VALUE 999999999999999999.
       01 K3  PIC 999 VALUE 999.
       01 R   PIC -(9)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = (BIG * BIG * K3 + 2.0E0) - BIG * BIG * K3
           DISPLAY R
           STOP RUN.
      *>--- test
      *> id: pb4599_final_transfer_quotient_intermediate_prohibited
      *> rules: [DOC-A.1-123, GR-8.8.1.2-1]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4599 review finding R1-5 (docs/CONFORMANCE.md
      *> DOC-A.1-82 and DOC-A.1-123): a native statement that carries
      *> a floating-point literal forms its quotient on the SDIDI
      *> lane, whose intermediate is screened by INTERMEDIATE ROUNDING
      *> IS PROHIBITED: 11.9.11.2 rule 3 d) "If the PROHIBITED phrase
      *> is specified and an intermediate value cannot be represented
      *> exactly in SDIDI form, the EC-SIZE-TRUNCATION exception
      *> condition is set to exist" (cite.py: OK 11.9.11.2). The
      *> quotient of an exact wide dividend over such a literal
      *> divides the EXACT dividend (PB4599) and must stay screened.
      *>
      *> EXPECTED VALUES, DERIVED (Python integers), with
      *> A = 10**15 - 1 and A*A*A = 999999999999997000000000000002
      *> 999999999999999 (45 digits):
      *>   IPX1  A*A*A / (A*A*1.0E0) = A exactly, so it is
      *>         representable in an SDIDI: no size error, A stored.
      *>   IPX2  A*A*A / 7.0E30: A**3 is not divisible by 7 (A mod 7
      *>         = 5, A**3 mod 7 = 6), so the quotient is a
      *>         non-terminating decimal, not exact in 34 digits: the
      *>         size error condition exists. The plain quotient
      *>         A*A*A / (A*A*7) (no literal, no SDIDI lane) is not
      *>         screened and stores the truncated 142857142857142.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4599INTERPROH.
       OPTIONS.
           INTERMEDIATE ROUNDING IS PROHIBITED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    PIC 9(18) VALUE 999999999999999.
       01 R    PIC S9(18) VALUE 7.
       01 E1   PIC -(18)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = A * A * A / (A * A * 1.0E0)
               ON SIZE ERROR DISPLAY "IPX1  SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "IPX1  NO SIZE ERROR"
           END-COMPUTE
           MOVE R TO E1
           DISPLAY "IPX1  " E1
           COMPUTE R = A * A * A / 7.0E30
               ON SIZE ERROR DISPLAY "IPX2  SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "IPX2  NO SIZE ERROR"
           END-COMPUTE
           COMPUTE R = A * A * A / (A * A * 7)
               ON SIZE ERROR DISPLAY "PLAIN SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "PLAIN NO SIZE ERROR"
           END-COMPUTE
           MOVE R TO E1
           DISPLAY "PLAIN " E1
           GOBACK.
       END PROGRAM PB4599INTERPROH.
      *>--- test
      *> id: pb4599_final_transfer_quotient_intermediate_prohibited_85
      *> rules: [DOC-A.1-123, GR-8.8.1.2-1]
      *>---
      *> kb/Work PB4599: the OPTIONS paragraph's INTERMEDIATE
      *> ROUNDING clause of
      *> pb4599_final_transfer_quotient_intermediate_prohibited is a
      *> COBOL-2014 introduction (ISO 11.9.11); below it the program
      *> is refused at the clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4599INTERPROH85.
       OPTIONS.
           INTERMEDIATE ROUNDING IS PROHIBITED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    PIC 9(18) VALUE 999999999999999.
       01 R    PIC S9(18) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = A * A * A / 7.0E30
           STOP RUN.
      *>--- test
      *> id: pb4599_final_transfer_quotient_over_exact_operands
      *> rules: [DOC-A.1-123, GR-8.8.1.2-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4599 (docs/CONFORMANCE.md DOC-A.1-123): under NATIVE
      *> arithmetic the quotient that IS the final transfer to a
      *> resultant divides the operands' EXACT values and is rounded
      *> once, at the resultant. A dividend past the Int128 carrier
      *> (a nested product of 39 to 77 digits) used to enter the
      *> quotient as its 34-digit round-to-odd image, so
      *> A * A * A / (A * A) of A = 999999999999999 stored
      *> 999999999999998 where the value is 999999999999999.
      *> ISO 8.8.1.3: "Native arithmetic is an implementor-defined
      *> method of evaluating an arithmetic expression" (cite.py: OK
      *> 8.8.1.3); CLAUDE.md rule 1 makes GnuCOBOL the answer, whose
      *> cob_decimal_div shifts the EXACT dividend and truncates, so
      *> an integer quotient is exact. 14.7.7 rule 3 NOTE 1: ROUNDED
      *> governs the final transfer to the resultant (cite.py: OK
      *> 14.7.7). 14.7.5 case 2: a zero divisor is a size error
      *> (cite.py: OK 14.7.5).
      *>
      *> EXPECTED VALUES, DERIVED (Python integers), with
      *> A = 10**15 - 1:
      *>   A*A*A = 999999999999997000000000000002999999999999999
      *>           (45 digits), A*A = 999999999999998000000000000001.
      *>   WIT   A*A*A / (A*A) = A = 999999999999999.
      *>   WIT2  the same into two receivers: A and A.
      *>   POW   A ** 3 / A ** 2 = A.
      *>   POW3  A ** 3 / A = A*A = 999999999999998000000000000001.
      *>   NEG   - A*A*A / (A*A) = -A.
      *>   SCAL  A*A*A / (A*A*10) = A / 10 = 99999999999999.9 into
      *>         V9(3): 99999999999999.900.
      *>   HALF  A*A*A / (A*A*0.5) = 2A = 1999999999999998.
      *>   TIE   A*A*A / (A*A*2) = A / 2 = 499999999999999.5, an
      *>         exact tie: truncated 499999999999999, ROUNDED
      *>         (NEAREST-AWAY-FROM-ZERO) 500000000000000. The image
      *>         of the dividend put it just below the tie.
      *>   SDID  A*A*A / (A*A*1.0E0) = A: the divisor is exact on the
      *>         wide form beside an SDIDI-carried literal.
      *>   DIVG  DIVIDE FUNCTION ABS (A*A*A) BY FUNCTION ABS (A*A)
      *>         GIVING R and GIVING R R2: the function operands are
      *>         exact wide values, so A in each receiver.
      *>   DIVR  DIVIDE FUNCTION ABS (A*A*A + 7) BY FUNCTION ABS (A*A)
      *>         GIVING R REMAINDER R2: A*A*A + 7 = A * (A*A) + 7 with
      *>         7 < A*A, so R = A and R2 = 7 (14.9.12.4 GR7: the
      *>         dividend less the subsidiary quotient times the
      *>         divisor, formed from the exact values; the 34-digit
      *>         images gave 998 and a remainder of 6 or -1).
      *>   BIGD  A*A*A*A / (A*A*A) = A, a 60-digit dividend over a
      *>         45-digit divisor: a divisor past 41 digits leaves the
      *>         wide form once the dividend is aligned 36 digits past
      *>         it, so its quotient digits are drawn from the remainder
      *>         (the review round-1 finding R1-1). Also into two
      *>         receivers (BIGD2) and DIVIDE ... GIVING ... REMAINDER
      *>         (BIGDR): A*A*A*A + 7 = A * (A*A*A) + 7, so A and 7.
      *>   MULI  MULTIPLY FUNCTION ABS (B * B * B) BY C, with B =
      *>         5**17 / 10**17 and C = 2**51: B*B*B*C = 5**51 * 2**51
      *>         / 10**51 = 1 exactly (Python integers), 1.000 in
      *>         V9(3). The in-place format keeps the FUNCTION operand's
      *>         exact value as the GIVING format does; its 34-digit
      *>         image gave 0.999 (review round-1 finding R1-2).
      *>   NEST  A*A*A / (A*A) in a relation (a nested quotient) is
      *>         the exact A: IF ... = A is true.
      *>   ZERO  A*A*A / (A - A) is the size error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4599FINALQUOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    PIC 9(18) VALUE 999999999999999.
       01 R    PIC S9(18).
       01 R2   PIC S9(18).
       01 R31  PIC S9(31).
       01 RS   PIC S9(18)V9(3).
       01 E1   PIC -(18)9.
       01 E2   PIC -(18)9.
       01 E31  PIC -(31)9.
       01 ES   PIC -(18)9.9(3).
       01 B    PIC V9(17) VALUE 0.00000762939453125.
       01 C    PIC 9(16)V9(3) VALUE 2251799813685248.
       01 EDC  PIC -(16)9.9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = A * A * A / (A * A)
           MOVE R TO E1
           DISPLAY "WIT   " E1
           COMPUTE R R2 = A * A * A / (A * A)
           MOVE R TO E1
           MOVE R2 TO E2
           DISPLAY "WIT2  " E1 " " E2
           COMPUTE R = A ** 3 / A ** 2
           MOVE R TO E1
           DISPLAY "POW   " E1
           COMPUTE R31 = A ** 3 / A
           MOVE R31 TO E31
           DISPLAY "POW3  " E31
           COMPUTE R = - A * A * A / (A * A)
           MOVE R TO E1
           DISPLAY "NEG   " E1
           COMPUTE RS = A * A * A / (A * A * 10)
           MOVE RS TO ES
           DISPLAY "SCAL  " ES
           COMPUTE R = A * A * A / (A * A * 0.5)
           MOVE R TO E1
           DISPLAY "HALF  " E1
           COMPUTE R = A * A * A / (A * A * 2)
           MOVE R TO E1
           DISPLAY "TIE   " E1
           COMPUTE R ROUNDED = A * A * A / (A * A * 2)
           MOVE R TO E1
           DISPLAY "TIER  " E1
           COMPUTE R = A * A * A / (A * A * 1.0E0)
           MOVE R TO E1
           DISPLAY "SDID  " E1
           DIVIDE FUNCTION ABS (A * A * A) BY FUNCTION ABS (A * A)
               GIVING R
           MOVE R TO E1
           DISPLAY "DIVG  " E1
           DIVIDE FUNCTION ABS (A * A * A) BY FUNCTION ABS (A * A)
               GIVING R R2
           MOVE R TO E1
           MOVE R2 TO E2
           DISPLAY "DIVG2 " E1 " " E2
           DIVIDE FUNCTION ABS (A * A * A + 7) BY FUNCTION ABS (A * A)
               GIVING R REMAINDER R2
           MOVE R TO E1
           MOVE R2 TO E2
           DISPLAY "DIVR  " E1 " " E2
           COMPUTE R = A * A * A * A / (A * A * A)
           MOVE R TO E1
           DISPLAY "BIGD  " E1
           COMPUTE R R2 = A * A * A * A / (A * A * A)
           MOVE R TO E1
           MOVE R2 TO E2
           DISPLAY "BIGD2 " E1 " " E2
           DIVIDE FUNCTION ABS (A * A * A * A + 7)
               BY FUNCTION ABS (A * A * A) GIVING R REMAINDER R2
           MOVE R TO E1
           MOVE R2 TO E2
           DISPLAY "BIGDR " E1 " " E2
           MULTIPLY FUNCTION ABS (B * B * B) BY C
           MOVE C TO EDC
           DISPLAY "MULI  " EDC
           IF A * A * A / (A * A) = A
              DISPLAY "NEST  EQ"
           ELSE
              DISPLAY "NEST  NE"
           END-IF
           COMPUTE R = A * A * A / (A - A)
               ON SIZE ERROR DISPLAY "ZERO  SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "ZERO  NO SIZE ERROR"
           END-COMPUTE
           GOBACK.
       END PROGRAM PB4599FINALQUOT.
      *>--- test
      *> id: pb4599_final_transfer_quotient_over_exact_operands_85
      *> rules: [DOC-A.1-123, GR-8.8.1.2-1]
      *>---
      *> kb/Work PB4599: the lane of
      *> pb4599_final_transfer_quotient_over_exact_operands needs a
      *> resultant past 18 digits for its A ** 3 / A witness, which
      *> COBOL-2002 introduced (ISO 13.18.40.3; the 2002 limit is 31
      *> digits). Under --std 85 the program is refused at the item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4599QUOT85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    PIC 9(18) VALUE 999999999999999.
       01 R31  PIC S9(31).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R31 = A ** 3 / A
           STOP RUN.
      *>--- test
      *> id: pb4599_final_transfer_quotient_prohibited
      *> rules: [DOC-A.1-123, GR-8.8.1.2-1]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4599 (docs/CONFORMANCE.md DOC-A.1-123): the
      *> final-transfer quotient of exact operands is the exact
      *> quotient. A = 10**15 - 1, so A * A * A / (A * A) is the
      *> integer A (Python integers): with ROUNDED MODE IS PROHIBITED
      *> the value is exactly representable in the receiver, so no
      *> size error is raised and A is stored (14.7.4.3 rule 7:
      *> PROHIBITED raises only for a value not exactly representable;
      *> cite.py: OK 14.7.4.3). The 34-digit image of the 45-digit
      *> dividend made the quotient 999999999999998.99..., inexact.
      *> ROUNDED MODE IS is a COBOL-2014 phrase (ISO 14.7.4; the
      *> refusal below it is pb4599_final_transfer_quotient_prohibited_2002).
      *>   PROH  A*A*A / (A*A) = 999999999999999, no size error.
      *>   PROHI A*A*A / (A*A*2) = A / 2 = 499999999999999.5 is not
      *>         representable in PIC S9(18): the size error
      *>         EC-SIZE-TRUNCATION, the receiver unchanged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4599PROHIBITED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    PIC 9(18) VALUE 999999999999999.
       01 R    PIC S9(18) VALUE 7.
       01 E1   PIC -(18)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R ROUNDED MODE IS PROHIBITED = A * A * A / (A * A)
               ON SIZE ERROR DISPLAY "PROH  SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "PROH  NO SIZE ERROR"
           END-COMPUTE
           MOVE R TO E1
           DISPLAY "PROH  " E1
           COMPUTE R ROUNDED MODE IS PROHIBITED
                   = A * A * A / (A * A * 2)
               ON SIZE ERROR DISPLAY "PROHI SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "PROHI NO SIZE ERROR"
           END-COMPUTE
           MOVE R TO E1
           DISPLAY "PROHI " E1
           GOBACK.
       END PROGRAM PB4599PROHIBITED.
      *>--- test
      *> id: pb4599_final_transfer_quotient_prohibited_2002
      *> rules: [DOC-A.1-123, GR-8.8.1.2-1]
      *>---
      *> kb/Work PB4599: the ROUNDED MODE IS phrase of
      *> pb4599_final_transfer_quotient_prohibited is a COBOL-2014
      *> introduction (ISO 14.7.4); below it the program is refused
      *> at the phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4599PROH2002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    PIC 9(18) VALUE 999999999999999.
       01 R    PIC S9(18) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R ROUNDED MODE IS PROHIBITED = A * A * A / (A * A)
           STOP RUN.
      *>--- test
      *> id: pb4641_final_transfer_quotient_of_sdidi_operands
      *> rules: [DOC-A.1-123, GR-8.8.1.2-1]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> Accepted from 2014 (kb/Work PB5613): a literal here has a significand of more than 31 digits or an exponent of four
      *> digits, which §2002:8.3.1.2.2.2 refuses at 2002 (31 digits, a maximum of three exponent digits).
      *> kb/Work PB4641 (docs/CONFORMANCE.md DOC-A.1-123): under NATIVE
      *> arithmetic the quotient that IS the final transfer is
      *> rounded ONCE, at the receiver (14.7.7 NOTE 1: ROUNDED applies
      *> only to the transfer; cite.py: OK 14.7.7). The quotient of two
      *> floating-point literals is formed on the 34-digit SDIDI, and
      *> its own rounding at the INTERMEDIATE ROUNDING mode was a
      *> second rounding: the quotient
      *> 9.999999999999999999999999999999999E-1 / 2.0E0 has 35
      *> significant digits, .49999999999999999999999999999999995 (an
      *> exact tie at the 35th), which the 34-digit rounding took UP
      *> to .5, so ROUNDED stored 1 and a truncating receiver .5000...
      *> where the value lies below .5. 8.8.1.3 leaves native
      *> evaluation to the implementor (cite.py: OK 8.8.1.3); CLAUDE.md
      *> rule 1 sends the latitude to GnuCOBOL, whose quotient is
      *> exact before the one store.
      *>
      *> EXPECTED VALUES, DERIVED (Python Decimal, exact):
      *> 0.9999999999999999999999999999999999 / 2
      *>   = 0.49999999999999999999999999999999995
      *>   ROUND  ROUNDED into PIC 9 (nearest away): 0
      *>   TRUNC  truncated into V9(30): .499999999999999999999999999999
      *>   NEG    the negated quotient truncated: -.499999...
      *>   EXACT  1.0E0 / 4.0E0 = .25 exactly, ROUNDED to V9(1): .3
      *>          (nearest-away on the exact tie .25; an exact
      *>          quotient must not be disturbed by the odd digit).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4641FINALQUOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R    PIC 9.
       01 RT   PIC V9(30).
       01 RN   PIC SV9(30).
       01 RE   PIC V9.
       01 ET   PIC .9(30).
       01 EN   PIC -.9(30).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R ROUNDED
               = 9.999999999999999999999999999999999E-1 / 2.0E0
           DISPLAY "ROUND  " R
           COMPUTE RT
               = 9.999999999999999999999999999999999E-1 / 2.0E0
           MOVE RT TO ET
           DISPLAY "TRUNC  " ET
           COMPUTE RN
               = -9.999999999999999999999999999999999E-1 / 2.0E0
           MOVE RN TO EN
           DISPLAY "NEG    " EN
           COMPUTE RE ROUNDED = 1.0E0 / 4.0E0
           DISPLAY "EXACT  " RE
           GOBACK.
       END PROGRAM PB4641FINALQUOT.
