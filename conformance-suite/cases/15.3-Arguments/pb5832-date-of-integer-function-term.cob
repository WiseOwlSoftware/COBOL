      *>--- conformance-case
      *> id: pb5832-date-of-integer-function-term
      *> rules: [AR-15.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: FUNCTION SQRT (N) + 1 is not "an arithmetic
      *>   expression that will always result in an integer value"
      *>   (2.41421... at N = 2), and DATE-OF-INTEGER's argument is an
      *>   integer argument (§2002:15.2 AR5: "An arithmetic expression
      *>   that will always result in an integer value or an integer
      *>   data item shall be specified"), so the program is not
      *>   conforming 2002 source and the standard requires no
      *>   particular result of it; RAISED, DONE is WiseOwl COBOL's
      *>   handling of it (kb/Work PB5889).
      *> WiseOwl COBOL's integer-argument screen (kb/Work PB5889) refuses an
      *> argument only when it can name a value of the operands at which the
      *> expression is not an integer, and accepts the rest with a run-time
      *> check of the value. This test is one it accepts:
      *> With N = 2, SQRT (N) + 1 is 2.41421...; SQRT is a numeric
      *> function (§2002:15.68), whose values the screen does not model,
      *> so the value is checked at run time.
      *> A value that is not an integer is then an incorrect argument, and
      *> "the EC-ARGUMENT-FUNCTION exception condition is set to exist"
      *> (§2002:15.2 p3). Checking is turned on, so the declarative shows
      *> RAISED and RESUME continues with the next statement (EXPECTED:
      *> RAISED, DONE). At COBOL-85 the same run terminates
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
           STOP RUN.
