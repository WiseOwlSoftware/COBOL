      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5886-random-seed-quotient
      *> rules: [AR-15.3-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5886 refused FUNCTION ORD (A) / 2 as RANDOM's
      *> seed.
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
      *> ORD (A) / 2 is 33.5 for A = "B"; the value is checked at run
      *> time.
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
       PROGRAM-ID. PB5886G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC X VALUE "B".
       01  R  PIC S9(18).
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
           COMPUTE R = FUNCTION RANDOM (FUNCTION ORD (A) / 2) * 1000.
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5886G.
      *>--- test
      *> id: pb5886-standard-decimal-intermediate
      *> rules: [AR-15.3-6]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5886 refused B27 / 0.0001 / 16384 * 16384 * 0.0001
      *> under STANDARD-DECIMAL.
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
      *> Its exact value is B27, but a standard-decimal intermediate
      *> keeps 34 significant digits (§2023:8.8.1.5.2), and the
      *> quotient by 16384 needs 37 at B27 = 999...9, so the
      *> expression's value there is ...998.9999. The exact value has
      *> no counterexample, so the value the arithmetic computes is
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
       PROGRAM-ID. PB5886L.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B27 PIC 9(27) VALUE 999999999999999999999999999.
       01  R   PIC 9(4).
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
           COMPUTE R = FUNCTION MOD
               (B27 / 0.0001 / 16384 * 16384 * 0.0001, 1000).
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5886L.
      *>--- test
      *> id: pb5886-standard-decimal-power
      *> rules: [AR-15.3-6]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5886 refused the same expression to the power 1
      *> under STANDARD-DECIMAL.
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
      *> As pb5886-standard-decimal-intermediate: the computed value
      *> is ...998.9999 (§2023:8.8.1.5.2), and ** 1 keeps it; the
      *> value is checked at run time.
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
       PROGRAM-ID. PB5886N.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B27 PIC 9(27) VALUE 999999999999999999999999999.
       01  R   PIC 9(4).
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
           COMPUTE R = FUNCTION MOD
               ((B27 / 0.0001 / 16384 * 16384 * 0.0001) ** 1, 1000).
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5886N.
      *>--- test
      *> id: pb5886_integer_term_shapes
      *> rules: [AR-15.3-6]
      *> accept: [85, 2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5886 - the complement of the fail-closed type 6
      *> screen: integer terms, and sums, differences and products
      *> of them, stay integer arguments.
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
      *> An integer function is an integer term by its type, so
      *> with A = "B" (ordinal 67 in the native collating sequence,
      *> as ORD ("A") is 66) and N = 1, MOD (x, 1000) is x for each
      *> argument below (§2023:15.64.4 RV1):
      *>   FUNCTION ORD (A)                       = 67
      *>   FUNCTION ORD (A) * 2 + 1               = 135
      *>   FUNCTION ORD (A) - FUNCTION INTEGER (N) = 66
      *>   FUNCTION ORD (A) * FUNCTION MOD (N 3)  = 67
      *>   FUNCTION ORD (A) * 0.5 * 2             = 67
      *>   7 / 7 + N (a literal quotient of 1)    = 2
      *>   N ** 2 + FUNCTION ORD (A)              = 68
      *>   - FUNCTION ORD (A) + 100               = 33
      *> A function whose type depends on its arguments' types takes
      *> an argument's type from the same reading (kb/Work PB5886
      *> review round 2, R2-1): MAX of integer arguments is an
      *> integer function (§2023:15.59.1), and WN / 2 * 2 and S * 10
      *> are integer arguments. With WN = 3 and S = 1.5:
      *>   FUNCTION MAX (WN / 2 * 2)              = 3
      *>   FACTORIAL (FUNCTION MAX (S * 10) - 12) = 3! = 6
      *>   FUNCTION MAX (FUNCTION MIN (WN / 2 * 2), 1) = 3
      *> A screen that refused a function term for its shape, or a
      *> literal quotient that is an integer, fails here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5886K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC X VALUE "B".
       01  N  PIC 9 VALUE 1.
       01  WN PIC 9 VALUE 3.
       01  S  PIC 9V9 VALUE 1.5.
       01  R  PIC 9(4).
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD (FUNCTION ORD (A), 1000).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (FUNCTION ORD (A) * 2 + 1, 1000).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (FUNCTION ORD (A)
               - FUNCTION INTEGER (N), 1000).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (FUNCTION ORD (A)
               * FUNCTION MOD (N 3), 1000).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (FUNCTION ORD (A) * 0.5 * 2, 1000).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (7 / 7 + N, 1000).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (N ** 2 + FUNCTION ORD (A), 1000).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (- FUNCTION ORD (A) + 100, 1000).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (FUNCTION MAX (WN / 2 * 2), 1000).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION FACTORIAL (FUNCTION MAX (S * 10) - 12).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (FUNCTION MAX
               (FUNCTION MIN (WN / 2 * 2), 1), 1000).
           MOVE R TO R-E
           DISPLAY R-E.
           EXIT PROGRAM.
       END PROGRAM PB5886K.
      *>--- test
      *> id: pb5886_native_quotient_chain
      *> rules: [AR-15.3-6]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5886 review R3-1 - the native twin of
      *> pb5886-standard-decimal-intermediate: the same argument
      *> under native arithmetic (no ARITHMETIC clause, §2023:11.9.5)
      *> is an integer argument.
      *>
      *> §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value
      *> or an integer data item shall be specified". A quotient by
      *> a literal whose reciprocal terminates is the product by
      *> that reciprocal: B27 / 0.0001 is B27 * 10000, and the
      *> reciprocal of 16384 has 14 fraction digits, which a native
      *> nested quotient keeps (the guard digits of the numeric
      *> design's quotient rule), so B27 / 0.0001 / 16384 * 16384 *
      *> 0.0001 is exactly B27. With B27 = 999...9 (27 nines),
      *> MOD (B27, 1000) is 999 (§2023:15.64.4 RV1). The same argument
      *> to the power 1 is the same value, so the second line is 999
      *> too (review R4-1; refused under STANDARD-DECIMAL,
      *> pb5886-standard-decimal-power).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5886M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B27 PIC 9(27) VALUE 999999999999999999999999999.
       01  R   PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD
               (B27 / 0.0001 / 16384 * 16384 * 0.0001, 1000).
           DISPLAY R.
           COMPUTE R = FUNCTION MOD
               ((B27 / 0.0001 / 16384 * 16384 * 0.0001) ** 1, 1000).
           DISPLAY R.
           GOBACK.
       END PROGRAM PB5886M.
      *>--- test
      *> id: pb5889_function_meaning_identities
      *> rules: [AR-15.3-6]
      *> accept: [85, 2014, 2023]
      *>---
      *> kb/Work PB5889 - an integer argument that is an integer
      *> only by a function's meaning is legal source and is
      *> accepted at every edition.
      *>
      *> §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value
      *> or an integer data item shall be specified"; §1989:A.2.2
      *> AR4 (cite.py --check): "An arithmetic expression which
      *> will always result in an integer value must be specified".
      *> Each argument below always results in an integer, so the
      *> program conforms and must be accepted (§2023:4.2.2;
      *> §1985:I.1.5.2 "must fully support all the language
      *> elements of that subset"). The type bar of §2023:8.4.3.2.3
      *> SR11 and §1989:A.2.3 GR2 reaches a numeric function only
      *> where the function itself is the integer operand; here it
      *> is an operand of a subtraction or an addition.
      *> A one-argument MAX returns its argument (§2023:15.59.4),
      *> a one-argument MIN returns its argument (§2023:15.63.4),
      *> and MEAN of two equal values is that value (§2023:15.60.1).
      *> EXPECTED, with S2 = 1.5, G2 = -2.5 and N = 4:
      *> S2 - MAX (S2) + 3 = 3, FACTORIAL (3) = 6 (IDMX);
      *> MEAN (N, N) + 1 = 5, FACTORIAL (5) = 120 (IDMN);
      *> S2 - MIN (S2) + 2 = 2, FACTORIAL (2) = 2 (IDMI);
      *> G2 - MAX (G2) + 4 = 4, FACTORIAL (4) = 24 (IDMG).
      *> The screen neither proves nor refutes these forms, so each
      *> argument is checked at run time and passes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5889A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S2  PIC S9V9 VALUE 1.5.
       01  G2  PIC S9V9 VALUE -2.5.
       01  N   PIC 9 VALUE 4.
       01  R   PIC 9(9).
       01  R-E PIC ZZZZZZZZ9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = FUNCTION FACTORIAL (S2 - FUNCTION MAX (S2) + 3).
           MOVE R TO R-E
           DISPLAY "IDMX " R-E.
           COMPUTE R = FUNCTION FACTORIAL (FUNCTION MEAN (N, N) + 1).
           MOVE R TO R-E
           DISPLAY "IDMN " R-E.
           COMPUTE R = FUNCTION FACTORIAL (S2 - FUNCTION MIN (S2) + 2).
           MOVE R TO R-E
           DISPLAY "IDMI " R-E.
           COMPUTE R = FUNCTION FACTORIAL (G2 - FUNCTION MAX (G2) + 4).
           MOVE R TO R-E
           DISPLAY "IDMG " R-E.
           EXIT PROGRAM.
       END PROGRAM PB5889A.
      *>--- test
      *> id: pb5889_run_time_check
      *> rules: [AR-15.3-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5889 - from COBOL-2002 an integer argument the
      *> screen neither proves nor refutes is accepted, and a value
      *> that is not an integer at run time is EC-ARGUMENT-FUNCTION.
      *>
      *> §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value or
      *> an integer data item shall be specified". FUNCTION ORD (A)
      *> / 2 is an integer for some values of A and not for others;
      *> the screen does not know ORD's values, so it names no
      *> counterexample and the program is accepted (§2023:4.2.2 "it
      *> is left to the implementor's discretion to determine what
      *> is syntactically distinguishable"). At run time an
      *> incorrect value is §2023:15.3 AR14 (cite.py --check): "the
      *> EC-ARGUMENT-FUNCTION exception condition is set to exist".
      *> Checking is on, so the declarative runs and RESUME goes on
      *> with the next statement.
      *> EXPECTED: ORD ("A") is 66 in the native collating sequence,
      *> so MOD (33, 7) = 5 (INTEGER 0005); ORD ("B") / 2 is 33.5,
      *> so RAISED, then DONE.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5889C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC X VALUE "A".
       01  R  PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       P1.
           COMPUTE R = FUNCTION MOD (FUNCTION ORD (A) / 2, 7).
           DISPLAY "INTEGER " R.
           MOVE "B" TO A.
           COMPUTE R = FUNCTION MOD (FUNCTION ORD (A) / 2, 7).
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5889C.
      *>--- test
      *> id: pb5891-impure-identity
      *> rules: [AR-15.3-6]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5891 refused FUNCTION RANDOM - FUNCTION RANDOM +
      *> 1.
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
      *> Two references to RANDOM are two values, so the argument is
      *> an integer only if they are equal; the screen names no
      *> counterexample (RANDOM's values are the function's), and the
      *> value is checked at run time. The declarative shows nothing,
      *> so the run ends DONE whichever way the check decides
      *> (EXPECTED: DONE).
      *>
      *> Checking for EC-ARGUMENT-FUNCTION is on (§2023:15.3 AR14).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5891A2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R  PIC S9(18).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD
               (FUNCTION RANDOM - FUNCTION RANDOM + 1, 7).
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5891A2.
      *>--- test
      *> id: pb5891-sdidi-lane-identity
      *> rules: [AR-15.3-6]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5891 refused an identity whose cancelled SQRT pair
      *> puts the sum on the SDIDI.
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
      *> The SDIDI keeps 34 significant digits (§2023:8.8.1.5.2) and
      *> X * 10.25 over the 31-digit X needs 35, so it is rounded to
      *> one fraction digit there and the value is no integer; the
      *> exact value has no counterexample, so the computed value is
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
       PROGRAM-ID. PB5891C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 99 VALUE 4.
       01  X  PIC 9(31) VALUE 9999999999999999999999999999999.
       01  Y  PIC 9(31) VALUE 2050000000000000000000000000000.
       01  R  PIC 9(4).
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
           COMPUTE R = FUNCTION MOD ((Y * 100 - (FUNCTION SQRT (N)
               - FUNCTION SQRT (N) + X * 10.25)) * 4, 1000).
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5891C.
      *>--- test
      *> id: pb5891-standard-binary-argument
      *> rules: [AR-15.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB5891 review R4-2 - an integer argument written as
      *> an arithmetic expression under ARITHMETIC IS STANDARD-BINARY
      *> draws the mode's own refusal (COBOL0806, kb/Work PB4463),
      *> never a compiler crash.
      *>
      *> §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value
      *> or an integer data item shall be specified". The type 6
      *> classifier asked the standard-binary intermediate's
      *> precision, which no expression is evaluated in, and the
      *> compiler stopped with an unhandled exception.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5891K.
       OPTIONS.
           ARITHMETIC IS STANDARD-BINARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 99 VALUE 3.
       01  R  PIC 9(18).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION FACTORIAL (N * (N + 1) / 2).
           STOP RUN.
      *>--- test
      *> id: pb5891-table-two-subscripts
      *> rules: [AR-15.3-6]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5891 refused T (I) * (T (J) + 1) / 2.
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
      *> With T (1) = 1, T (2) = 0, I = 1 and J = 2 the argument is
      *> 0.5. T (I) and T (J) are one element when I = J, so the
      *> screen does not treat them as independent operands and names
      *> no counterexample; the value is checked at run time.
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
       PROGRAM-ID. PB5891E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB.
           05  T  PIC 99 OCCURS 3 TIMES.
       01  I  PIC 9 VALUE 1.
       01  J  PIC 9 VALUE 2.
       01  R  PIC S9(18).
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
           MOVE 1 TO T (1).
           MOVE 0 TO T (2).
           COMPUTE R = FUNCTION FACTORIAL (T (I) * (T (J) + 1) / 2).
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5891E.
      *>--- test
      *> id: pb5891-wide-exponent-power
      *> rules: [AR-15.3-6]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5891 refused 1 ** (X * X), a power with a wide
      *> exponent, in a sum on the SDIDI.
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
      *> The sum above the power is on the SDIDI, where X * 10.25
      *> needs 35 significant digits (§2023:8.8.1.5.2) and is rounded
      *> to one fraction digit, so the value is no integer; the exact
      *> value has no counterexample, so the computed value is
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
       PROGRAM-ID. PB5891H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X  PIC 9(31) VALUE 9999999999999999999999999999999.
       01  Y  PIC 9(31) VALUE 2050000000000000000000000000000.
       01  R  PIC 9(4).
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
           COMPUTE R = FUNCTION MOD ((Y * 100 - (1 ** (X * X) - 1
               + X * 10.25)) * 4, 1000).
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5891H.
