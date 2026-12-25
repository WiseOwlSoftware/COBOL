      *>--- conformance-case
      *> id: fn85-date-of-integer-argument-with-a-fraction
      *> rules: [1989-AR-A.2.12.3-1, 1989-AR-A.2.2-4,
      *>    1985-SR-IV.4.3.8.3.3-1, 2002-AR-15.17.2-1,
      *>    2014-AR-15.19.2-1, AR-15.22.3-1]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "the argument rule states that the argument is an
      *>    integer, and a literal with a fraction is visibly none"}
      *> control: fn85-integer-arguments-ok
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.12.3 AR1: "Argument-1 is a positive integer that
      *> represents a number of days succeeding December 31, 1600, in
      *> the Gregorian calendar." (§1989:A.2.2 AR4: "An arithmetic
      *> expression which will always result in an integer value must
      *> be specified.") The argument has a fraction. Fails if the
      *> marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85FI02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ASCII-ORDER.
       SPECIAL-NAMES.
           ALPHABET ASCII-ORDER IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-C     PIC X.
       01  WS-D     PIC X(3).
       01  WS-N     PIC 9(8).
       01  WS-N-X REDEFINES WS-N PIC X(8).
       01  WS-A     PIC 9.99.
       PROCEDURE DIVISION.
       P-1.
           MOVE FUNCTION CHAR (FUNCTION ORD ("Q")) TO WS-C
           DISPLAY "CHAR            " WS-C
<<         COMPUTE WS-N = FUNCTION DATE-OF-INTEGER (2.5)
           DISPLAY "DATE-OF-INTEGER " WS-N-X
           COMPUTE WS-N = FUNCTION DAY-OF-INTEGER (2)
           DISPLAY "DAY-OF-INTEGER  " WS-N-X
           COMPUTE WS-N = FUNCTION FACTORIAL (5)
           DISPLAY "FACTORIAL       " WS-N-X
           COMPUTE WS-N = FUNCTION INTEGER-OF-DATE (16010103)
           DISPLAY "INTEGER-OF-DATE " WS-N-X
           COMPUTE WS-N = FUNCTION INTEGER-OF-DAY (1601004)
           DISPLAY "INTEGER-OF-DAY  " WS-N-X
           COMPUTE WS-N = FUNCTION MOD (17 5)
           DISPLAY "MOD             " WS-N-X
           COMPUTE WS-A = FUNCTION ANNUITY (0 2)
           DISPLAY "ANNUITY         " WS-A
           IF FUNCTION RANDOM (7) < 1
               DISPLAY "RANDOM          BELOW ONE"
           END-IF
           COMPUTE WS-N ROUNDED = FUNCTION SQRT (4)
           DISPLAY "SQRT            " WS-N-X
           COMPUTE WS-N = FUNCTION ORD ("B")
               - FUNCTION ORD ("A")
           DISPLAY "ORD             " WS-N-X
           MOVE "abc" TO WS-D
           MOVE FUNCTION UPPER-CASE (WS-D) TO WS-D
           DISPLAY "UPPER-CASE      " WS-D
           STOP RUN.
