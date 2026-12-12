*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1-integer-arity
*> rules: [FMT-15.44.2]
*> portable: unverified
*>---
      *> ISO §2023:15.44.2 — the general format is `FUNCTION INTEGER ( argument-1 )`: two underlined words and ONE
      *> parenthesized argument, with no optional element and no repetition. §2023:15.3 makes that format the
      *> authority on the count — "The definition of a function specifies the number of arguments required,
      *> which may be zero, one, or more" — so the two-argument list below is not a reference to this
      *> function, and §2023:15.44 offers no second format it could be.
      *>
      *> Written at EVERY edition the row spans: §2023:15.44's format is unchanged across 85 / 2002 / 2014 / 2023,
      *> so the rejection is too, and an arity model that lived behind an edition gate would show up here.
      *> The ACCEPT side is conformance:cases/15.42.3-Argument-rule/l1_integer_family_notes and conformance:cases/15.44.3-Argument-rule/l1_integer_floor_85.
      *> Expected: COBOL1504, the §2023:15.3 argument-count diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1INTARITY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9V99 VALUE 1.50.
       01 B PIC S9V99 VALUE 2.25.
       01 R PIC S9(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION INTEGER(A B).
           DISPLAY R.
           STOP RUN.
*>--- test
*> id: pb5575-integer-argument-rounded-2014
*> rules: [RV-15.44.4-1]
*> accept: [2014]
*> portable: unverified
*>---
*> kb/Work PB5575, VCR row 7.81. Under ARITHMETIC IS STANDARD (2014, an
*> obsolete element) a standard intermediate data item that "is the
*> argument of a function and there is no equivalent arithmetic
*> expression defined for the rules of the function" is rounded to 31
*> digits (§2014:8.8.1.3.1.3.1 situation 2). The 2014 INTEGER function
*> has no equivalent arithmetic expression and no exception
*> (§2014:15.40.3 RV1), so 1 / K * K, the 32-digit
*> .99999999999999999999999999999999, is rounded to 1 and INTEGER of it
*> is 1. At 2002 the argument "is not rounded" (§2002:15.34.3 RV1) and the
*> value is 0 (8.8.1.3@2002-STANDARD-ARITHMETIC/
*> pb5575-std-arith-function-values). INTEGER-PART has an equivalent
*> arithmetic expression, so its own argument keeps all 32 digits, but
*> that expression is (FUNCTION SIGN (argument-1) * FUNCTION INTEGER
*> (FUNCTION ABS (argument-1))) (§2014:15.45.3 RV1), and the argument of
*> its INTEGER is rounded as above: 1 (kb/Work PB6069). A
*> comparison among the arguments of MAX is not rounded either
*> (situation 1): MAX (1 / K * K, .9999999999999999999999999999999) is the
*> 32 nines, which less the 31 nines is 9E-32, so 9 after * 10 ** 32
*> (a rounded argument would make it 1 and the difference 10).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5575I4.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K   PIC 9 VALUE 3.
01 I   PIC S9(9).
01 M   PIC 99.
PROCEDURE DIVISION.
    COMPUTE I = FUNCTION INTEGER (1 / K * K)
    DISPLAY "INTEGER " I
    COMPUTE I = FUNCTION INTEGER-PART (1 / K * K)
    DISPLAY "INTEGER-PART " I
    COMPUTE M = (FUNCTION MAX (1 / K * K, .9999999999999999999999999999999)
                 - .9999999999999999999999999999999) * 10 ** 32
    DISPLAY "MAX " M
    GOBACK.
END PROGRAM PB5575I4.
*>--- test
*> id: pb6749_wide_floor_below_2002
*> rules: [RV-15.44.4-1]
*> portable: unverified
*>---
      *> kb/Work PB6749 - the negative of pb6749_wide_floor_work_bound. The wide form's 77 digits exist because COBOL-2002 allows
      *> fixed-point items and literals of 19 through 31 digits (the edition's digit capacity, EditionInfo.MaxDigits); COBOL-85
      *> limits a numeric item: "The number of digit positions that can be described by the PICTURE character-string must range from 1
      *> to 18 inclusive" (§1985:VI.5.9.4 GR3a, cite.py: OK), so a PICTURE of 31 digits is refused by code COBOL0802 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6749WG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC S9(31) VALUE 9999999999999999999999999999999.
       01 B  PIC S9(30)V9 VALUE 123456.7.
       01 R  PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION REM (FUNCTION INTEGER (A * B), 1000)
           DISPLAY R
           STOP RUN.
*>--- test
*> id: pb6749_wide_floor_work_bound
*> rules: [RV-15.44.4-1, DOC-A.1-123]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB6749 - a wide-form function call whose digit bound passes the 77 digits of the exact wide intermediate must not
      *> round to the 34 digits of the SDIDI when the value itself fits. FUNCTION INTEGER of a 77-digit product counted a 78th digit
      *> "for the floor" even when the argument has a fraction digit to give it back, fell to its SDIDI body and rounded.
      *> ISO §2023:15.44.4 RV1: "The returned value is the greatest integer less than or equal to the value of argument-1."
      *> (cite.py: OK 15.44.4 RV1). §2023:8.8.1.3: native arithmetic is implementor-defined for "all integer and numeric functions"
      *> (cite.py: OK 8.8.1.3), so CLAUDE.md rule 1 takes GnuCOBOL's arbitrary-precision temporary (DOC-A.1-123, PB3953) as the answer:
      *> each leg shows the EXACT value of its expression.
      *>
      *> EXPECTED VALUES, DERIVED (A = 10**31 - 1, B = 123456.7, C = 1, D = 10**14 - 1, A2 = 10**31 - 1):
      *>   A * B * C = 1234566999999999999999999999999876543.3 (77 digits declared: 31 + 31 + 15).
      *>   Leg 1 INTEGER is the greatest integer <= that value, ...876543, and REM (x, 1000) of it is +543 (the sign of the dividend).
      *>   Leg 2 the same with the 14-digit twin of C, 76 digits declared: +543 as well; the value does not depend on a picture width.
      *>   Leg 3 INTEGER of the NEGATED product is the greatest integer <= -...876543.3, which is -...876544, so REM is -544.
      *>   Leg 4 RANGE (A * A2 * D, 1) = A * A2 * D - 1; A * A2 * D ends in 999 ((-1)**3 mod 1000), so REM is +998. Its work is
      *>         76 + 1 = 77 digits, still on the wide form.
      *>   Leg 5 MEDIAN (A * A2 * C, 1, 3) is the middle of the sorted three, 3 (§2023:15.61.4 RV1); its work is 77 + 2 = 79 digits,
      *>         past the wide form, so it is formed on the run-time-scaled exact form, and the middle value 3 is exact there: +003.
      *> Each leg can fail on its own: legs 1 and 3 if INTEGER's work bound charges the carry digit of a floor to a value with a
      *> fraction, leg 2 if the width of a picture changes the answer, leg 4 if the bound moved below RANGE's one digit, leg 5 if a
      *> call past the bound stops being formed exactly.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6749WF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC S9(31) VALUE 9999999999999999999999999999999.
       01 A2 PIC S9(31) VALUE 9999999999999999999999999999999.
       01 B  PIC S9(30)V9 VALUE 123456.7.
       01 C  PIC 9(15) VALUE 1.
       01 D  PIC 9(14) VALUE 99999999999999.
       01 D1 PIC 9(14) VALUE 1.
       01 R  PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION REM (FUNCTION INTEGER (A * B * C), 1000)
           DISPLAY R
           COMPUTE R = FUNCTION REM (FUNCTION INTEGER (A * B * D1), 1000)
           DISPLAY R
           COMPUTE R = FUNCTION REM (FUNCTION INTEGER (0 - A * B * C), 1000)
           DISPLAY R
           COMPUTE R = FUNCTION REM (FUNCTION RANGE (A * A2 * D, 1), 1000)
           DISPLAY R
           COMPUTE R = FUNCTION REM (FUNCTION MEDIAN (A * A2 * C, 1, 3), 1000)
           DISPLAY R
           GOBACK.
END PROGRAM PB6749WF.
