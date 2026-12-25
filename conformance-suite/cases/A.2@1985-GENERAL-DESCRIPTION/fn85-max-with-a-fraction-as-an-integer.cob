      *>--- conformance-case
      *> id: fn85-max-with-a-fraction-as-an-integer
      *> rules: [1989-GR-A.2.23.1-T1.4, 1989-GR-A.2.3-2,
      *>    1989-AR-A.2.28.3-1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the type of each function is in its definition, so
      *>    the argument is visibly a numeric function"}
      *> control: fn85-integer-arguments-ok
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.3 GR2: "A numeric function may not be referenced
      *> where an integer operand is required, even though a particular
      *> reference may yield an integer value." MOD requires integers
      *> (§1989:A.2.28.3 AR1). §1989:A.2.23.1:
      *> arguments of the kind "Numeric (some arguments may be
      *> integer)" make MAX a numeric function. 17, the greatest and
      *> the first, is an integer and 2.5 is not. A compiler that calls
      *> MAX an integer function, or takes its type from the first
      *> argument, accepts the marked line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85FI13.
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
<<         COMPUTE WS-N = FUNCTION MOD (FUNCTION MAX (17 2.5) 5)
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
