      *>--- conformance-case
      *> id: fn85-numeric-function-as-a-sending-item
      *> rules: [1989-GR-A.2.3-2, 1985-SR-IV.4.3.8.3.3-4,
      *>    1985-GR-IV.4.3.4-p3]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the type of each function is in its definition, and
      *>    the sending operand of a MOVE is visibly no arithmetic
      *>    expression"}
      *> control: fn85-integer-arguments-ok
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.3 GR2: "A numeric function may be used only in an
      *> arithmetic expression." The sending operand of a MOVE
      *> statement is an identifier or a literal, not an arithmetic
      *> expression. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85FI12.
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
<<         MOVE FUNCTION SQRT (4) TO WS-N
           DISPLAY "SQRT            " WS-N-X
           COMPUTE WS-N = FUNCTION ORD ("B")
               - FUNCTION ORD ("A")
           DISPLAY "ORD             " WS-N-X
           MOVE "abc" TO WS-D
           MOVE FUNCTION UPPER-CASE (WS-D) TO WS-D
           DISPLAY "UPPER-CASE      " WS-D
           STOP RUN.
