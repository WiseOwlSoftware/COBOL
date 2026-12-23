      *>--- conformance-case
      *> id: pb5886-quotient-of-integer-functions
      *> rules: [AR-15.3-6, RV-15.6-T21.38]
      *> accept: {from: 2002}
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: FUNCTION INTEGER (N) / FUNCTION INTEGER (M) is 0.5 at N = 1, M = 2, so the integer
      *>   argument is not "An arithmetic expression that will always
      *>   result in an integer value or an integer data item"
      *>   (§2002:15.2 AR5; §2023:15.3 AR6) and the program does not
      *>   conform; "The results of violating the formats or rules of
      *>   standard COBOL are undefined unless otherwise specified"
      *>   (§2002:3.3). RAISED / DONE is WiseOwl COBOL's treatment
      *>   (kb/Work PB5889), not a requirement of the standard.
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
           STOP RUN.
