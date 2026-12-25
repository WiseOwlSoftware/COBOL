      *>--- conformance-case
      *> id: fn85-integer-arguments-ok
      *> rules: [1989-AR-A.2.9.3-1, 1989-AR-A.2.12.3-1,
      *>    1989-AR-A.2.13.3-1, 1989-AR-A.2.14.3-1, 1989-AR-A.2.16.3-1,
      *>    1989-AR-A.2.17.3-1, 1989-AR-A.2.28.3-1, 1989-AR-A.2.35.3-1,
      *>    1989-AR-A.2.6.3-3, 1989-AR-A.2.2-4, 1985-SR-IV.4.3.8.3.3-1,
      *>    1985-SR-IV.4.3.8.3.3-4, 2002-AR-15.17.2-1,
      *>    2014-AR-15.19.2-1, AR-15.22.3-1, 2002-AR-15.19.2-1,
      *>    2014-AR-15.21.2-1, AR-15.24.3-1, 2002-AR-15.36.2-1,
      *>    2014-AR-15.42.2-1, AR-15.46.3-1, 2002-AR-15.37.2-1,
      *>    2014-AR-15.43.2-1, AR-15.47.3-1]
      *> accept: {from: 85}
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> The control of the fn85- tests that name it: each function has
      *> the integer that its definition asks for, and each integer or
      *> numeric function is in an arithmetic expression
      *> (§1985:IV.4.3.8.3.3 SR4). December 31, 1600 is day 0, so day 2
      *> is January 2, 1601. The flagged tests change one statement
      *> each.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85FI00.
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
           COMPUTE WS-N = FUNCTION DATE-OF-INTEGER (2)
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
