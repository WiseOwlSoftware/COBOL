      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5209_all_subscript_reference_modified
      *> rules: [AR-15.3-14, SR-8.4.2.3.3-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5209 (the 1985 twin is cases/IV.4.3.8.4@1985-
      *> Reference-Modification/pb5209_all_subscript_reference_
      *> modified_85). §2023:8.4.2.3.3 SR6: "The subscript ALL may be
      *> used only" in an intrinsic function argument; §2023:15.3: "the
      *> effect is as if each table element associated with that
      *> subscript position were specified", so each implicit element
      *> carries the reference modifier written after the subscripts.
      *> TE holds ABC DEF GHI, NE 419 275 638, C2 PQ RS / TU VW.
      *>   MAX (TE (ALL) (2:1))          B E H        -> H  (was COBOL2363)
      *>   MAX (TE OF TT (ALL) (2:1))    qualified    -> H
      *>   MIN (TE (ALL) (K:)), K = 2    BC EF HI     -> BC (no length)
      *>   MAX (NE (ALL) (3:1))          9 5 8        -> 9  (a DISPLAY
      *>                                 numeric element, SR1)
      *>   MIN (C2 (ALL ALL) (2:1))      Q S U W      -> Q
      *>   MAX (C2 (1 ALL) (1:1) "A")    P R A        -> R
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5209B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TT.
           05 TE PIC X(3) OCCURS 3.
       01  TN.
           05 NE PIC 9(3) OCCURS 3.
       01  T2.
           05 R2 OCCURS 2.
              10 C2 PIC X(2) OCCURS 2.
       01  W PIC X(3).
       01  K PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCDEFGHI" TO TT.
           MOVE "419275638" TO TN.
           MOVE "PQRSTUVW" TO T2.
           MOVE FUNCTION MAX (TE (ALL) (2:1)) TO W.
           DISPLAY "REFMOD [" W "]".
           MOVE FUNCTION MAX (TE OF TT (ALL) (2:1)) TO W.
           DISPLAY "QUAL [" W "]".
           MOVE FUNCTION MIN (TE (ALL) (K:)) TO W.
           DISPLAY "OPEN [" W "]".
           MOVE FUNCTION MAX (NE (ALL) (3:1)) TO W.
           DISPLAY "NUM [" W "]".
           MOVE FUNCTION MIN (C2 (ALL ALL) (2:1)) TO W.
           DISPLAY "TWO [" W "]".
           MOVE FUNCTION MAX (C2 (1 ALL) (1:1) "A") TO W.
           DISPLAY "MIX [" W "]".
           GOBACK.
       END PROGRAM PB5209B.
      *>--- test
      *> id: pb5208-power-fractional-exponent
      *> rules: [AR-15.3-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5208 refused N ** 0.5.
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
      *> With N = 3, N ** 0.5 is the square root of 3; the screen
      *> evaluates a power only to an integer exponent, so it names
      *> no counterexample and the value is checked at run time.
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
       PROGRAM-ID. PB5208NB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       01  R PIC 9(4).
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
           COMPUTE R = FUNCTION FACTORIAL (N ** 0.5).
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5208NB.
      *>--- test
      *> id: pb5208-power-negative-exponent
      *> rules: [AR-15.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB5208 - an integer argument written as a power that
      *> does not always result in an integer value.
      *>
      *> §2023:15.3 type 6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value or
      *> an integer data item shall be specified"; §1989:A.2.2 AR4
      *> says the same at COBOL-85. With N = 3, N ** -1 is 1/3, so
      *> the program is refused (COBOL1627) at every edition, as
      *> FUNCTION MOD (N / 2, 7) is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5208NA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       01  R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD (N ** -1, 7).
           STOP RUN.
      *>--- test
      *> id: pb5208-power-signed-exponent
      *> rules: [AR-15.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB5208 - an integer argument written as a power that
      *> does not always result in an integer value.
      *>
      *> §2023:15.3 type 6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value or
      *> an integer data item shall be specified"; §1989:A.2.2 AR4
      *> says the same at COBOL-85. M is signed, so with N = 3 and
      *> M = -1 N ** M is 1/3, and the program is refused
      *> (COBOL1627) at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5208NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       01  M PIC S9 VALUE -1.
       01  R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD (N ** M, 7).
           STOP RUN.
      *>--- test
      *> id: pb5208_power_integral_exponents
      *> rules: [AR-15.3-6]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5208 - the complement of the power arm of the
      *> §2023:15.3 type 6 screen: powers that ALWAYS result in an
      *> integer value are integer arguments.
      *>
      *> §2023:15.3 type 6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value or
      *> an integer data item shall be specified"; §1989:A.2.2 AR4
      *> the same. An integer item raised to a non-negative integer
      *> literal, to an unsigned integer item, or to the negation of
      *> a negated unsigned integer item is an integer for every
      *> value of the items, so each is admitted. With N = 3 and
      *> U = 2: MOD (9, 7) is 2 three times, and N ** 0 is 1. A
      *> screen that refused a power for its shape alone fails here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5208A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       01  U PIC 9 VALUE 2.
       01  R PIC 9(4).
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD (N ** 2, 7).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (N ** U, 7).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (N ** - (- U), 7).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (N ** 0, 7).
           MOVE R TO R-E
           DISPLAY R-E.
           EXIT PROGRAM.
       END PROGRAM PB5208A.
      *>--- test
      *> id: pb5345-power-literal-base
      *> rules: [AR-15.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB5345 - an integer argument written as a power
      *> whose base is an integer literal of 2 or more, or the same
      *> item as its exponent, or which sits under a negation.
      *>
      *> §2023:15.3 type 6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value or
      *> an integer data item shall be specified"; §1989:A.2.2 AR4
      *> says the same at COBOL-85. M is signed: 2 ** M is 1/2 at
      *> M = -1, M ** M is 1/4 at M = -2, and - (N ** -1) is
      *> -1/3 at N = 3. Each is refused (COBOL1627) at every
      *> edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5345NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       01  M PIC S9 VALUE -1.
       01  R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD (2 ** M, 7).
           COMPUTE R = FUNCTION MOD (M ** M, 7).
           COMPUTE R = FUNCTION MOD (- (N ** -1), 7).
           STOP RUN.
      *>--- test
      *> id: pb5345_power_failopen_shapes
      *> rules: [AR-15.3-6]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5345, PB5886 - the complement of the literal-base
      *> arm of the §2023:15.3 type 6 power screen: a literal integer
      *> base to an unsigned integer item, and the literal 1 to any
      *> integer item, are integer arguments.
      *>
      *> §2023:15.3 type 6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value or
      *> an integer data item shall be specified"; §1989:A.2.2 AR4
      *> the same. A literal base to an unsigned integer item is an
      *> integer (2 ** 2 is 4, MOD (4, 7) is 4); 1 ** M is 1 for
      *> every integer M (MOD (1, 7) is 1). Since kb/Work PB5886
      *> the screen fails closed, so 1024 ** K over K PIC 9V9 (an
      *> exponent that is not an integer term) is refused
      *> (pb5886-power-shapes). A screen that refused a literal base
      *> for its shape alone fails here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5345A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  M PIC S9 VALUE -2.
       01  U PIC 9 VALUE 2.
       01  R PIC 9(4).
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD (2 ** U, 7).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (1 ** M, 7).
           MOVE R TO R-E
           DISPLAY R-E.
           EXIT PROGRAM.
       END PROGRAM PB5345A.
      *>--- test
      *> id: pb5832-date-of-integer-function-term
      *> rules: [AR-15.3-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5832 refused FUNCTION SQRT (N) + 1 as DATE-OF-
      *> INTEGER's argument.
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
      *> With N = 2, SQRT (N) + 1 is 2.41421...; SQRT is a numeric
      *> function, whose values the screen does not model, so the
      *> value is checked at run time (§2023:15.22.3 AR1).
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
       PROGRAM-ID. PB5832D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 9 VALUE 2.
       01  R  PIC 9(8).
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
           COMPUTE R = FUNCTION DATE-OF-INTEGER (FUNCTION SQRT (N) + 1).
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5832D.
      *>--- test
      *> id: pb5832-day-of-integer-function-term
      *> rules: [AR-15.3-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5832 refused FUNCTION SQRT (N) + 1 as DAY-OF-
      *> INTEGER's argument.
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
      *> With N = 2, SQRT (N) + 1 is 2.41421...; SQRT is a numeric
      *> function, so the value is checked at run time (§2023:15.24.3
      *> AR1).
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
       PROGRAM-ID. PB5832Y.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 9 VALUE 2.
       01  R  PIC 9(8).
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
           COMPUTE R = FUNCTION DAY-OF-INTEGER (FUNCTION SQRT (N) + 1).
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5832Y.
      *>--- test
      *> id: pb5832-item-quotient
      *> rules: [AR-15.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB5832 - an integer argument written as a quotient
      *> of two items, which does not always result in an integer
      *> value.
      *>
      *> §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value
      *> or an integer data item shall be specified"; §1989:A.2.2
      *> AR4 says the same at COBOL-85, where no run-time check
      *> catches the value. With A = 1 and B = 3, A / B is 1/3, so
      *> the program is refused (COBOL1627) at every edition, as
      *> FUNCTION MOD (N / 2, 7) is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5832I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC 9 VALUE 7.
       01  B  PIC 9 VALUE 2.
       01  R  PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD (A / B, 3).
           STOP RUN.
      *>--- test
      *> id: pb5832-mean-term
      *> rules: [AR-15.3-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5832 refused FUNCTION MEAN (A, 0) + 1.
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
      *> MEAN (A, 0) is A / 2 (§2023:15.60.1), so the argument is 1.5
      *> at A = 1; MEAN is a numeric function, so the value is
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
       PROGRAM-ID. PB5832M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC 9 VALUE 1.
       01  R  PIC 9(8).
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
           COMPUTE R = FUNCTION MOD (FUNCTION MEAN (A, 0) + 1, 3).
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5832M.
      *>--- test
      *> id: pb5832-numeric-function-term
      *> rules: [AR-15.3-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5832 refused FUNCTION SQRT (N) + 64 as CHAR's
      *> argument.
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
      *> With N = 2, SQRT (N) + 64 is no integer; SQRT is a numeric
      *> function, so the value is checked at run time.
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
       PROGRAM-ID. PB5832F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 9 VALUE 2.
       01  C  PIC X.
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
           MOVE FUNCTION CHAR (FUNCTION SQRT (N) + 64) TO C.
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5832F.
