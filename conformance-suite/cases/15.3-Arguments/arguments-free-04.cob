*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4709-abs-parenthesized-fraction-literal
*> rules: [AR-15.3-6]
*> portable: unverified
*>---
      *> PB4709 review round 1, R1-2 (the sibling of pb4709_integer_row_scale_zero) - a parenthesized sole literal is read as the bare
      *> literal is, by its FORM: §2023:8.3.3.3.2 (cite.py --check 8.3.3.3.2 "An integer literal is a fixed-point numeric literal that
      *> contains no decimal point" OK) makes 1.0 no integer literal, though its value is integral. So ABS((1.0)) and ABS(1.0) are
      *> both the Numeric row (the per-function result tables of §2023:15.7.1 and its siblings, cite.py --check 15.7.1 OK), so each is a
      *> numeric function (§2023:15.2 GR4) whose value is a Noninteger sender, and §2023:14.9.25.3 SR10 (Table 16, cite.py --check 14.9.25.3
      *> OK) does not move it to an alphanumeric receiver - COBOL0819. The branch under review had typed the parenthesized spelling
      *> Integer by VALUE and so accepted it where the bare spelling was refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB4709PARENLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A10  PIC X(10).
       PROCEDURE DIVISION.
           MOVE FUNCTION ABS((1.0)) TO A10
           STOP RUN.
*>--- test
*> id: pb4709-counter-register-non-integral-sum
*> rules: [AR-15.3-6]
*> portable: unverified
*>---
      *> PB4709 review round 1 (the sibling arm of pb4709_integer_row_scale_zero) - ISO §2023:15.3 AR6 (cite.py --check 15.3 OK): an
      *> Integer argument is "an arithmetic expression that will always result in an integer value". LINAGE-COUNTER is an unsigned
      *> integer data item (§2023:8.4.3.14.4 GR1), so every term of LINAGE-COUNTER OF F + 0.5 but 0.5 is an integer and the sum is never
      *> one: FACTORIAL's integer argument position (§2023:15.36.3 AR1, cite.py --check 15.36.3 OK) refuses it - COBOL1627. The screen used
      *> to read the register as an unknown term and fail open.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB4709COUNTERSUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "negpb4709countersum.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F LINAGE IS 10 LINES.
       01 R    PIC X(10).
       WORKING-STORAGE SECTION.
       01 T    PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE T = FUNCTION FACTORIAL(LINAGE-COUNTER OF F + 0.5)
           STOP RUN.
*>--- test
*> id: pb4709-integer-function-term-non-integral-sum
*> rules: [AR-15.3-6]
*> portable: unverified
*>---
      *> PB4709 (the sibling arm of pb4709_integer_expression_argument) - ISO §2023:15.3 AR6 (cite.py --check 15.3 OK): an Integer
      *> argument is "an arithmetic expression that will always result in an integer value". An INTEGER-type function-identifier is an
      *> integer for every reference (§2023:15.2), so in I2 + 0.5 + FUNCTION INTEGER(S2) every term but 0.5 is an integer and the sum is
      *> never one (3 + 0.5 + 2 = 5.5): FACTORIAL's integer argument position (§2023:15.36.3 AR1, cite.py --check 15.36.3 OK) refuses
      *> it - COBOL1627. The screen used to read the function term as unknown and fail open.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB4709FUNCSUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I2    PIC 9(2) VALUE 3.
       01 S2    PIC 9V9 VALUE 2.5.
       01 T     PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE T = FUNCTION FACTORIAL(
               I2 + 0.5 + FUNCTION INTEGER(S2))
           STOP RUN.
*>--- test
*> id: pb4709_integer_expression_argument
*> rules: [AR-15.3-6]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> PB4709 - ISO §2023:15.7.1 (cite.py --check 15.7.1 OK): "The type of this function depends on the argument type as follows: Integer
      *> -> Integer, Numeric -> Numeric", and §2023:15.3 AR6 (cite.py --check 15.3 OK): an Integer argument is "an arithmetic expression
      *> that will always result in an integer value or an integer data item". So ABS, MAX and MIN over an arithmetic expression that
      *> ALWAYS results in an integer - not only a bare integer item, a literal or a parenthesized one (pb4635_parenthesized_numeric_
      *> arguments) - are INTEGER functions, and an integer position may hold them. FACTORIAL's argument-1 "shall be an integer greater
      *> than or equal to zero" (§2023:15.36.3 AR1, cite.py --check 15.36.3 OK), and §2023:8.4.3.2.3 SR11 bars a NUMERIC function from such a
      *> position even when a particular reference would yield an integer; PERFORM ... TIMES asks the same of its count (§2023:14.9.28.3 SR2).
      *> The refusal that bounds the admission is pb4709-abs-non-integral-expression (this folder): S2 + 1 is not always an integer.
      *>
      *> EXPECTED VALUES, I2 = 3 and S2 = 2.5. I2 + 1 = 4, so FACTORIAL(ABS(4)) = 24; - I2 = -3, ABS = 3, FACTORIAL = 6; MAX(I2 + 1, 1)
      *> = 4, so the PERFORM body runs 4 times; MIN(I2 * 2 - 1, I2 + 7) = MIN(5, 10) = 5, FACTORIAL(5) = 120; INTEGER(2.5) is the
      *> greatest integer not greater than the argument, 2, so ABS(INTEGER(S2) + 1) = 3 and FACTORIAL(3) = 6 (an integer FUNCTION
      *> inside the expression is an integer for every reference, §2023:15.2 type 5); ABS(I2 - 5) = 2, FACTORIAL(2) = 2; 2 ** 2 - 7 = -3,
      *> ABS = 3, FACTORIAL(3) = 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4709INTEXPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I2   PIC 9(2) VALUE 3.
       01 S2   PIC 9V9 VALUE 2.5.
       01 T    PIC 9(4).
       01 CNT  PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE T = FUNCTION FACTORIAL(FUNCTION ABS(I2 + 1))
           DISPLAY "ADD=" T
           COMPUTE T = FUNCTION FACTORIAL(FUNCTION ABS(- I2))
           DISPLAY "NEGATE=" T
           PERFORM FUNCTION MAX(I2 + 1 1) TIMES
               ADD 1 TO CNT
           END-PERFORM
           DISPLAY "TIMES=" CNT
           COMPUTE T = FUNCTION FACTORIAL(FUNCTION MIN(I2 * 2 - 1 I2 + 7))
           DISPLAY "MIN=" T
           COMPUTE T = FUNCTION FACTORIAL(FUNCTION ABS(FUNCTION INTEGER(S2) + 1))
           DISPLAY "FUNCTION=" T
           COMPUTE T = FUNCTION FACTORIAL(FUNCTION ABS(I2 - 5))
           DISPLAY "SUBTRACT=" T
           COMPUTE T = FUNCTION FACTORIAL(FUNCTION ABS(2 ** 2 - 7))
           DISPLAY "POWER=" T
           GOBACK.
       END PROGRAM PB4709INTEXPR.
*>--- test
*> id: pb4709_integer_row_scale_zero
*> rules: [AR-15.3-6]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> PB4709 review round 1 - ISO §2023:15.2 GR5 (cite.py --check 15.2 OK): "An integer function has an operational sign and no digits
      *> to the right of the decimal point." §2023:15.3 AR6 (cite.py --check 15.3 OK) makes "an arithmetic expression that will always
      *> result in an integer value" an Integer argument, and the §2023:15.7.1 result table (cite.py --check 15.7.1 OK) gives ABS of an
      *> Integer argument the Integer type, as the sibling tables give MAX, MIN, RANGE and SUM. So an argument integral by VALUE but
      *> WRITTEN with fraction digits (I2 + 1.0, 1.5 + 0.5, 4 / 2, I2 ** 2.0, 1.0E0 + I2) selects the Integer row, and the returned
      *> value has no digits to the right of the decimal point: a MOVE of it to an alphanumeric receiver (§2023:14.9.25.3 SR10, Table 16: a Noninteger numeric sender does not
      *> move there, an Integer one does; cite.py --check 14.9.25.3 OK) delivers the digits of the integer, "4", never "4.0". The
      *> receivers are PIC X(3) so that a stored fraction ("4.0") shows instead of being cut off by the receiver's width. The
      *> multi-receiver form moves the one value "to the data item referenced by each identifier-2" (§2023:14.9.25.4 GR1, cite.py --check
      *> 14.9.25.4 OK), so the two forms may not differ.
      *>
      *> A COUNTER REGISTER is an unsigned integer data item (§2023:8.4.3.14.4 GR1), so ABS(LINAGE-COUNTER OF F + 1) is an Integer function
      *> too, and the product with 0 is 0 whatever the counter holds (FACTORIAL(0) = 1). (S2 - FUNCTION ABS(S2)) over a scaled S2 is
      *> refused since kb/Work PB5886: ABS of a scaled item is a numeric function, not an integer term (pb5886-numeric-function-terms).
      *>
      *> EXPECTED VALUES, I2 = 3: ABS(3 + 1) = 4; ABS(1.5 + 0.5) = 2; MAX(3 + 1, 1) = 4; ABS(3 * 2) = 6; SUM(3 + 1, 1) = 5;
      *> ABS(ABS(3 + 1) * 2) = 8; ABS(4 / 2) = 2; MIN(3 ** 2, 3) = 3; ABS(1 + 3) = 4; ABS(-2 * 3) = 6; FACTORIAL(ABS(3 - 3 + 1)) = 1.
      *> The bare literal 1.0 and the parenthesized (1.0) are a literal operand read by its FORM (§2023:8.3.3.3.2: an integer literal
      *> "contains no decimal point"), so they keep the Numeric row and are refused as a MOVE sender (pb4709-abs-parenthesized-fraction-literal).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4709SCALEZERO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb4709scalezero.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F LINAGE IS 10 LINES.
       01 R    PIC X(10).
       WORKING-STORAGE SECTION.
       01 I2   PIC 9(2) VALUE 3.
       01 A3   PIC X(3).
       01 A3B  PIC X(3).
       01 T    PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION ABS(I2 + 1.0) TO A3
           DISPLAY "ADD [" A3 "]"
           MOVE FUNCTION ABS(I2 + 1.0) TO A3 A3B
           DISPLAY "TWO [" A3 "] [" A3B "]"
           MOVE FUNCTION ABS(1.5 + 0.5) TO A3
           DISPLAY "FOLD [" A3 "]"
           MOVE FUNCTION MAX(I2 + 1.0 1) TO A3
           DISPLAY "MAX [" A3 "]"
           MOVE FUNCTION ABS(I2 * 2.0) TO A3
           DISPLAY "MUL [" A3 "]"
           MOVE FUNCTION SUM(I2 + 1.0 1) TO A3
           DISPLAY "SUM [" A3 "]"
           MOVE FUNCTION ABS(FUNCTION ABS(I2 + 1.0) * 2) TO A3
           DISPLAY "NEST [" A3 "]"
           MOVE FUNCTION ABS(4 / 2) TO A3
           DISPLAY "DIV [" A3 "]"
           MOVE FUNCTION MIN(I2 ** 2.0 3) TO A3
           DISPLAY "MIN [" A3 "]"
           MOVE FUNCTION ABS(1.0E0 + I2) TO A3
           DISPLAY "FLOAT [" A3 "]"
           MOVE FUNCTION ABS(-2.0 * I2) TO A3
           DISPLAY "NEG [" A3 "]"
           COMPUTE T = FUNCTION FACTORIAL(FUNCTION ABS(I2 - 3.0 + 1.0))
           DISPLAY "F3=" T
           COMPUTE T = FUNCTION FACTORIAL(
               FUNCTION ABS(LINAGE-COUNTER OF F + 1) * 0)
           DISPLAY "COUNTER=" T
           GOBACK.
       END PROGRAM PB4709SCALEZERO.
*>--- test
*> id: pb4757-abs-negated-sum-non-integral
*> rules: [AR-15.3-6]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4757 refused S2 + FUNCTION ABS (- S2), an integer
      *> only by ABS's meaning.
      *>
      *> kb/Work PB5889 (the ruling of 2026-11-21): the integer-
      *> argument screen refuses an argument only when it can name a
      *> value of the operands at which the expression is not an
      *> integer, and accepts the rest with a run-time check of the
      *> value. §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value or an
      *> integer data item shall be specified"; §1989:A.2.2 AR4
      *> (cite.py --check) the same at COBOL-85.
      *>
      *> ABS (- S2) is S2 (§2023:15.7.4), so the argument is 2 * S2,
      *> 0.4 at S2 = 0.2; ABS of a scaled item is a numeric function,
      *> whose values the screen does not model, so it names no
      *> counterexample and the value is checked at run time.
      *>
      *> From COBOL-2002 a value that is not an integer is an
      *> incorrect argument: §2023:15.3 AR14 (cite.py --check) "the
      *> EC-ARGUMENT-FUNCTION exception condition is set to exist".
      *> Checking is turned on, so the declarative shows RAISED and
      *> RESUME continues with the next statement (EXPECTED: RAISED,
      *> DONE). At COBOL-85 the same run terminates
      *> (pb5889_run_time_check_85).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB4757ABSNEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S2   PIC 9V9 VALUE 0.2.
       01 T    PIC 9(9).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           COMPUTE T = FUNCTION FACTORIAL (S2 + FUNCTION ABS (- S2))
           DISPLAY "DONE".
           GOBACK.
END PROGRAM NEGPB4757ABSNEG.
*>--- test
*> id: pb4757-abs-signed-sum-non-integral
*> rules: [AR-15.3-6]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4757 refused S2 + FUNCTION ABS (S2) over a signed
      *> S2.
      *>
      *> kb/Work PB5889 (the ruling of 2026-11-21): the integer-
      *> argument screen refuses an argument only when it can name a
      *> value of the operands at which the expression is not an
      *> integer, and accepts the rest with a run-time check of the
      *> value. §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value or an
      *> integer data item shall be specified"; §1989:A.2.2 AR4
      *> (cite.py --check) the same at COBOL-85.
      *>
      *> ABS (S2) is S2 where S2 is not negative (§2023:15.7.4), so
      *> the argument is 0.4 at S2 = 0.2; ABS of a scaled item is a
      *> numeric function, so the screen names no counterexample and
      *> the value is checked at run time.
      *>
      *> From COBOL-2002 a value that is not an integer is an
      *> incorrect argument: §2023:15.3 AR14 (cite.py --check) "the
      *> EC-ARGUMENT-FUNCTION exception condition is set to exist".
      *> Checking is turned on, so the declarative shows RAISED and
      *> RESUME continues with the next statement (EXPECTED: RAISED,
      *> DONE). At COBOL-85 the same run terminates
      *> (pb5889_run_time_check_85).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB4757ABSSGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S2   PIC S9V9 VALUE 0.2.
       01 T    PIC 9(9).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           COMPUTE T = FUNCTION FACTORIAL (S2 + FUNCTION ABS (S2))
           DISPLAY "DONE".
           GOBACK.
END PROGRAM NEGPB4757ABSSGN.
*>--- test
*> id: pb4757-abs-unsigned-sum-non-integral
*> rules: [AR-15.3-6]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4757 refused S2 + FUNCTION ABS (S2) over an
      *> unsigned S2.
      *>
      *> kb/Work PB5889 (the ruling of 2026-11-21): the integer-
      *> argument screen refuses an argument only when it can name a
      *> value of the operands at which the expression is not an
      *> integer, and accepts the rest with a run-time check of the
      *> value. §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value or an
      *> integer data item shall be specified"; §1989:A.2.2 AR4
      *> (cite.py --check) the same at COBOL-85.
      *>
      *> ABS (S2) is S2 (§2023:15.7.4), so the argument is 0.4 at S2
      *> = 0.2; ABS of a scaled item is a numeric function, so the
      *> screen names no counterexample and the value is checked at
      *> run time.
      *>
      *> From COBOL-2002 a value that is not an integer is an
      *> incorrect argument: §2023:15.3 AR14 (cite.py --check) "the
      *> EC-ARGUMENT-FUNCTION exception condition is set to exist".
      *> Checking is turned on, so the declarative shows RAISED and
      *> RESUME continues with the next statement (EXPECTED: RAISED,
      *> DONE). At COBOL-85 the same run terminates
      *> (pb5889_run_time_check_85).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB4757ABSSUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S2   PIC 9V9 VALUE 0.2.
       01 T    PIC 9(9).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           COMPUTE T = FUNCTION FACTORIAL (S2 + FUNCTION ABS (S2))
           DISPLAY "DONE".
           GOBACK.
END PROGRAM NEGPB4757ABSSUM.
*>--- test
*> id: pb4758_abs_literal_quotient_value
*> rules: [AR-15.3-6]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> PB4758 - ISO §2023:15.7.4 RV1a (cite.py --check 15.7.4 OK): FUNCTION ABS of a zero or positive argument is "(argument-1)", the
      *> equivalent arithmetic expression, so FUNCTION ABS (1 / 3 * 3) is the value the arithmetic expression 1 / 3 * 3 has, whatever
      *> number of digits the arithmetic keeps for the quotient: the two receivers (one picture) must agree. §2023:15.3 AR6 (cite.py
      *> --check 15.3 OK) makes an arithmetic expression that "will always result in an integer value" an Integer argument, and the
      *> compiler used to read the ALGEBRAIC value of 1 / 3 * 3 (exactly 1) as that proof and replaced the argument by the literal 1
      *> where COMPUTE stored 0.99999999. A quotient with a terminating value (4 / 2, 1 / 4 * 4) is exactly what the arithmetic stores,
      *> so ABS (4 / 2) stays an Integer function and returns 2.
      *>
      *> EXPECTED: ABS (1 / 3 * 3) equals 1 / 3 * 3 -> SAME; ABS (1 / 4 * 4) = 1 and ABS (4 / 2) = 2 -> the two integer digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4758LITQUOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X    PIC 9V9(8).
       01 Y    PIC 9V9(8).
       01 A3   PIC X(3).
       01 B3   PIC X(3).
       PROCEDURE DIVISION.
           COMPUTE X = 1 / 3 * 3
           COMPUTE Y = FUNCTION ABS (1 / 3 * 3)
           IF X = Y
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           MOVE FUNCTION ABS (1 / 4 * 4) TO A3
           MOVE FUNCTION ABS (4 / 2) TO B3
           DISPLAY "[" A3 "] [" B3 "]"
           GOBACK.
END PROGRAM PB4758LITQUOT.
*>--- test
*> id: pb4794_abs_literal_quotient_long
*> rules: [AR-15.3-6]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> PB4794 - ISO §2023:15.7.4 RV1a (cite.py --check 15.7.4 OK): FUNCTION ABS of a zero or positive argument is "(argument-1)", the
      *> equivalent arithmetic expression, so FUNCTION ABS (1 / 1048576 * 1048576) is the value the arithmetic expression has, into
      *> whichever receiver. The quotient 1 / 1048576 is a terminating decimal of 20 fraction digits, longer than the 14 a nested
      *> quotient is certain to keep (the receiver's scale decides the rest), so a receiver of one digit stores 0 for the expression
      *> and the compiler used to read the ALGEBRAIC value (exactly 1) as §2023:15.3 AR6's proof (cite.py --check 15.3 OK: "will
      *> always result in an integer value"), replace the argument by the literal 1 and store 1. A quotient of at most 14 fraction
      *> digits (1 / 16384 * 16384, 14 digits) is stored exactly, so its ABS stays an Integer function and returns 1.
      *>
      *> EXPECTED: the two receivers agree for every shape -> SAME SAME SAME.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4794LONGQUOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X1   PIC 9.
       01 Y1   PIC 9.
       01 X2   PIC 9V9.
       01 Y2   PIC 9V9.
       01 X3   PIC 9.
       01 Y3   PIC 9.
       PROCEDURE DIVISION.
           COMPUTE X1 = 1 / 1048576 * 1048576
           COMPUTE Y1 = FUNCTION ABS (1 / 1048576 * 1048576)
           IF X1 = Y1 DISPLAY "SAME" ELSE DISPLAY "DIFFERENT" END-IF
           COMPUTE X2 = 1 / 1048576 * 1048576
           COMPUTE Y2 = FUNCTION ABS (1 / 1048576 * 1048576)
           IF X2 = Y2 DISPLAY "SAME" ELSE DISPLAY "DIFFERENT" END-IF
           COMPUTE X3 = 1 / 16384 * 16384
           COMPUTE Y3 = FUNCTION ABS (1 / 16384 * 16384)
           IF X3 = Y3 DISPLAY "SAME" ELSE DISPLAY "DIFFERENT" END-IF
           GOBACK.
END PROGRAM PB4794LONGQUOT.
*>--- test
*> id: pb4794_abs_power_negative_exponent_legal
*> rules: [AR-15.3-6]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> PB4794 review R1-1 - ISO §2023:15.3 AR6 (cite.py --check 15.3 OK: "will always result in an integer value") and §2023:15.7.4 RV1a
      *> (FUNCTION ABS of a zero or positive argument is "(argument-1)"). 2 ** -20 is a power to an integer exponent, not a nested
      *> quotient: the arithmetic stores it exactly (0.00000095367431640625, 20 fraction digits), so 2 ** -20 * 1048576 is exactly 1,
      *> the argument of ABS always results in an integer, ABS is an Integer function and FUNCTION FACTORIAL accepts it.
      *> A power must not be cut at the 14 fraction digits a nested QUOTIENT keeps (PB4794).
      *>
      *> EXPECTED: FACTORIAL (1) = 1 -> 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4794POWNEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R    PIC 9(9).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION FACTORIAL (FUNCTION ABS (2 ** -20 * 1048576))
           DISPLAY R
           GOBACK.
END PROGRAM PB4794POWNEG.
*>--- test
*> id: pb4795-abs-of-sum-non-integral
*> rules: [AR-15.3-6]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4795 refused S2 + FUNCTION ABS (S2 + 1).
      *>
      *> kb/Work PB5889 (the ruling of 2026-11-21): the integer-
      *> argument screen refuses an argument only when it can name a
      *> value of the operands at which the expression is not an
      *> integer, and accepts the rest with a run-time check of the
      *> value. §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value or an
      *> integer data item shall be specified"; §1989:A.2.2 AR4
      *> (cite.py --check) the same at COBOL-85.
      *>
      *> ABS (S2 + 1) is S2 + 1 (§2023:15.7.4), so the argument is
      *> 1.4 at S2 = 0.2; a numeric function's value is not modelled,
      *> so the screen names no counterexample and the value is
      *> checked at run time.
      *>
      *> From COBOL-2002 a value that is not an integer is an
      *> incorrect argument: §2023:15.3 AR14 (cite.py --check) "the
      *> EC-ARGUMENT-FUNCTION exception condition is set to exist".
      *> Checking is turned on, so the declarative shows RAISED and
      *> RESUME continues with the next statement (EXPECTED: RAISED,
      *> DONE). At COBOL-85 the same run terminates
      *> (pb5889_run_time_check_85).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB4795ABSSUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S2   PIC 9V9 VALUE 0.2.
       01 T    PIC 9(9).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           COMPUTE T = FUNCTION FACTORIAL (S2 + FUNCTION ABS (S2 + 1))
           DISPLAY "DONE".
           GOBACK.
END PROGRAM NEGPB4795ABSSUM.
