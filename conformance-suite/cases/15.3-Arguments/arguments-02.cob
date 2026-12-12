      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5832-product-by-literal
      *> rules: [AR-15.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB5832 - an integer argument written as a product
      *> of an item and a literal, which does not always result in
      *> an integer value.
      *>
      *> §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value
      *> or an integer data item shall be specified"; §1989:A.2.2
      *> AR4 says the same at COBOL-85, where no run-time check
      *> catches the value. With WN = 1, WN * 0.5 is 0.5, so the
      *> program is refused (COBOL1627) at every edition, as
      *> FUNCTION FACTORIAL (WN / 2) is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5832P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WN PIC 9 VALUE 3.
       01  R  PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION FACTORIAL (WN * 0.5).
           STOP RUN.
      *>--- test
      *> id: pb5832-product-of-items
      *> rules: [AR-15.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB5832 (review R1-1) - a product of two items
      *> under a literal factor.
      *>
      *> §2023:15.3 AR6: "An arithmetic expression that will
      *> always result in an integer value or an integer data
      *> item shall be specified"; §1989:A.2.2 AR4 says the same
      *> at COBOL-85, where no run-time check catches the value.
      *> With A = 1 and B = 1, A * B * 0.5 is 0.5, so the argument
      *> is no integer. Refused (COBOL1627) at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5832P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC 9 VALUE 1.
       01  B  PIC 9 VALUE 3.
       01  R  PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION FACTORIAL (A * B * 0.5).
           STOP RUN.
      *>--- test
      *> id: pb5832-quotient-in-sum
      *> rules: [AR-15.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB5832 - an integer argument written as a quotient
      *> by a literal inside a sum, which does not always result in
      *> an integer value.
      *>
      *> §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value
      *> or an integer data item shall be specified"; §1989:A.2.2
      *> AR4 says the same at COBOL-85, where no run-time check
      *> catches the value. With WN = 1, WN / 2 + 1 is 1.5, so the
      *> program is refused (COBOL1627) at every edition, as
      *> FUNCTION FACTORIAL (WN / 2) is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5832Q.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WN PIC 9 VALUE 3.
       01  R  PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION FACTORIAL (WN / 2 + 1).
           STOP RUN.
      *>--- test
      *> id: pb5832_scaled_integral_shapes
      *> rules: [AR-15.3-6]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5832, PB5886 - the complement of the product arm
      *> of the type 6 screen: an expression that ALWAYS results in
      *> an integer value through literal factors is an integer
      *> argument. A product by a literal is exact, and a quotient
      *> by a literal whose reciprocal terminates is the product by
      *> that reciprocal (kb/Work PB5886 round 2), so the item's net
      *> coefficient decides; a quotient by an item is no integer
      *> term (pb5886-item-quotients).
      *>
      *> §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value
      *> or an integer data item shall be specified"; §1989:A.2.2
      *> AR4 the same. MOD's returned value is argument-1 -
      *> (argument-2 * FUNCTION INTEGER (argument-1 / argument-2))
      *> (§2023:15.64.4 RV1). With WN = 3, S = 1.5, U = 2 and
      *> N = 2 each argument-1 below is an integer, so:
      *>   WN * 0.5 * 2            = 3         MOD (3, 7) = 3
      *>   WN / 2 * 2              = 3         MOD (3, 7) = 3
      *>   WN * 0.5 + WN * 0.5     = 3         MOD (3, 7) = 3
      *>   S / 0.1                 = 15        MOD (15, 7) = 1
      *>   U * 4 / 2               = 4         MOD (4, 7) = 4
      *>   U * N * 2               = 8         MOD (8, 7) = 1
      *> A screen that refused a product by a fraction literal for
      *> its shape alone fails here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5832A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WN PIC 9 VALUE 3.
       01  S  PIC 9V9 VALUE 1.5.
       01  U  PIC 9 VALUE 2.
       01  N  PIC 9 VALUE 2.
       01  R  PIC 9(4).
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD (WN * 0.5 * 2, 7).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (WN / 2 * 2, 7).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (WN * 0.5 + WN * 0.5, 7).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (S / 0.1, 7).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (U * 4 / 2, 7).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (U * N * 2, 7).
           MOVE R TO R-E
           DISPLAY R-E.
           EXIT PROGRAM.
       END PROGRAM PB5832A.
      *>--- test
      *> id: pb5886-argument-2-quotient
      *> rules: [AR-15.3-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5886 refused FUNCTION ORD (A) / 4 as MOD's
      *> argument-2.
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
      *> ORD (A) is 67 for A = "B", so the argument is 16.75. A value
      *> of a FUNCTION is no value of the operands (the screen does
      *> not know its range), so the screen names no counterexample
      *> and the value is checked at run time.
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
       PROGRAM-ID. PB5886E.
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
           COMPUTE R = FUNCTION MOD (7, FUNCTION ORD (A) / 4).
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5886E.
      *>--- test
      *> id: pb5886-char-quotient
      *> rules: [AR-15.3-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5886 refused FUNCTION ORD (A) / 2 as CHAR's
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
      *> ORD (A) / 2 is 33.5 for A = "B" (ordinal 67); a value of a
      *> function is no value of the operands, so the value is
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
       PROGRAM-ID. PB5886F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC X VALUE "B".
       01  C  PIC X.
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
           MOVE FUNCTION CHAR (FUNCTION ORD (A) / 2) TO C.
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5886F.
      *>--- test
      *> id: pb5886-integer-function-fraction-factor
      *> rules: [AR-15.3-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5886 refused FUNCTION MOD (N 3) * 0.5.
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
      *> MOD (N 3) is 1 at N = 1, so the argument is 0.5; a value of
      *> a function is no value of the operands, so the value is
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
       PROGRAM-ID. PB5886B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 9 VALUE 1.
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
           COMPUTE R = FUNCTION FACTORIAL (FUNCTION MOD (N 3) * 0.5).
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5886B.
      *>--- test
      *> id: pb5886-integer-function-quotient
      *> rules: [AR-15.3-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5886 refused FUNCTION ORD (A) / 2 as FACTORIAL's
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
      *> ORD (A) / 2 is 33.5 for A = "B" (ordinal 67); a value of a
      *> function is no value of the operands, so the value is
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
       PROGRAM-ID. PB5886A.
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
           COMPUTE R = FUNCTION FACTORIAL (FUNCTION ORD (A) / 2).
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5886A.
      *>--- test
      *> id: pb5886-item-quotients
      *> rules: [AR-15.3-6]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5886 refused I / I + 65 as a quotient by an item.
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
      *> I / I + 65 is 66 wherever it is defined (I = 0 is a size
      *> error), so no value of I is a counterexample: the screen
      *> neither proves nor refutes it, and it is accepted and
      *> checked at run time. EXPECTED, with I = 6: MOD (66, 7) = 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5886H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  I  PIC 9(4) VALUE 6.
       01  R  PIC 9(18).
       01  R-E PIC ZZZZZZZZZZZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD (I / I + 65, 7).
           MOVE R TO R-E
           DISPLAY R-E.
           EXIT PROGRAM.
       END PROGRAM PB5886H.
      *>--- test
      *> id: pb5886-numeric-function-terms
      *> rules: [AR-15.3-6]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5886 refused S2 - FUNCTION MAX (S2) as a real term
      *> that does not cancel.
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
      *> A one-argument MAX returns its argument (§2023:15.59.4), so
      *> S2 - MAX (S2) is 0 for every S2: the program conforms and is
      *> accepted. EXPECTED, with S2 = 0.2: FACTORIAL (0) = 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5886I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S2 PIC 9V9 VALUE 0.2.
       01  R  PIC 9(18).
       01  R-E PIC ZZZZZZZZZZZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION FACTORIAL (S2 - FUNCTION MAX (S2)).
           MOVE R TO R-E
           DISPLAY R-E.
           EXIT PROGRAM.
       END PROGRAM PB5886I.
      *>--- test
      *> id: pb5886-power-shapes
      *> rules: [AR-15.3-6]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5886 refused 1024 ** K as a power whose exponent
      *> has fraction digits.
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
      *> 1024 is 2 ** 10, so 1024 ** K is 2 ** (10 * K), an integer
      *> for every value of K PIC 9V9: accepted, checked at run time.
      *> EXPECTED, with K = 0.5: 1024 ** 0.5 = 32, MOD (32, 7) = 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5886J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K  PIC 9V9 VALUE 0.5.
       01  R  PIC 9(18).
       01  R-E PIC ZZZZZZZZZZZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD (1024 ** K, 7).
           MOVE R TO R-E
           DISPLAY R-E.
           EXIT PROGRAM.
       END PROGRAM PB5886J.
      *>--- test
      *> id: pb5886-quotient-of-integer-functions
      *> rules: [AR-15.3-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5886 refused FUNCTION INTEGER (N) / FUNCTION
      *> INTEGER (M).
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
      *> With N = 1 and M = 2 the quotient is 0.5; a quotient by a
      *> function is no polynomial and its values are the function's,
      *> so the value is checked at run time.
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
       PROGRAM-ID. PB5886C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 9 VALUE 1.
       01  M  PIC 9 VALUE 2.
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
           COMPUTE R = FUNCTION FACTORIAL (FUNCTION INTEGER (N)
               / FUNCTION INTEGER (M)).
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5886C.
