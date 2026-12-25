      *>--- conformance-case
      *> id: fn85-function-as-a-receiving-item
      *> rules: [1989-GR-A.2.3-p1, 1985-SR-IV.4.3.8.3.3-3]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the receiving operand of the MOVE statement is
      *>    visibly a function"}
      *> control: fn85-integer-arguments-ok
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.3: "Data item functions are treated as elementary
      *> data items and can not be receiving operands." The marked line
      *> moves a literal to an alphanumeric function, which the next
      *> statement uses as a sending operand. Fails if the marked line
      *> is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85FI14.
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
<<         MOVE "abc" TO FUNCTION UPPER-CASE (WS-D)
           MOVE FUNCTION UPPER-CASE (WS-D) TO WS-D
           DISPLAY "UPPER-CASE      " WS-D
           STOP RUN.
