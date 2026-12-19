*>--- conformance-case
*> id: pb4757-abs-signed-sum-non-integral
*> rules: [AR-15.3-6]
*> accept: {from: 2002}
*> requires: [A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: S2 + FUNCTION ABS (S2) is not "an arithmetic expression that
*>   will always result in an integer value" (0.4 at S2 = 0.2), and FACTORIAL's
*>   argument is an integer argument (§2002:15.2 AR5: "An arithmetic expression
*>   that will always result in an integer value or an integer data item shall
*>   be specified"), so the program is not conforming 2002 source and the
*>   standard requires no particular result of it; RAISED, DONE is WiseOwl
*>   COBOL's handling of it (kb/Work PB5889).
      *> WiseOwl COBOL's integer-argument screen (kb/Work PB5889) refuses an
      *> argument only when it can name a value of the operands at which the
      *> expression is not an integer, and accepts the rest with a run-time
      *> check of the value. This test is one it accepts:
      *> ABS (S2) is S2 where S2 is not negative (§2002:15.6), so the
      *> argument of FACTORIAL is 0.4 at S2 = 0.2; ABS of a scaled item is a
      *> numeric function, so the screen names no counterexample and the
      *> value is checked at run time.
      *> A value that is not an integer is then an incorrect argument, and
      *> "the EC-ARGUMENT-FUNCTION exception condition is set to exist"
      *> (§2002:15.2 p3). Checking is turned on, so the declarative shows
      *> RAISED and RESUME continues with the next statement (EXPECTED:
      *> RAISED, DONE). At COBOL-85 the same run terminates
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
           STOP RUN.
