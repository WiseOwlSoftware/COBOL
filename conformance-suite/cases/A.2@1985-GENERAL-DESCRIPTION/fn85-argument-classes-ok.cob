      *>--- conformance-case
      *> id: fn85-argument-classes-ok
      *> rules: [1989-AR-A.2.23.3-1, 1989-AR-A.2.27.3-1,
      *>    1989-AR-A.2.32.3-1, 1989-AR-A.2.33.3-1, 1989-AR-A.2.42.3-1,
      *>    1985-SR-IV.4.3.8.3.3-1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> The control of the fn85- tests that name it. The arguments of
      *> the four series functions are alphabetic and alphanumeric,
      *> which may be mixed (§1989:A.2.23.3 AR1, A.2.27.3 AR1, A.2.32.3
      *> AR1, A.2.33.3 AR1). The first letters order them: BAT
      *> (alphabetic) is greater than ANT (alphanumeric), and each is
      *> the second argument where its ordinal number is asked for. The
      *> flagged tests change one statement each.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85FC00.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ASCII-ORDER.
       SPECIAL-NAMES.
           ALPHABET ASCII-ORDER IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ALPHA PIC A(3) VALUE "BAT".
       01  WS-TEXT  PIC X(3) VALUE "ANT".
       01  WS-CASH  PIC X(3) VALUE "F 7".
       01  WS-MARK  PIC X VALUE "F".
       01  WS-FIVE  PIC 9 VALUE 5.
       01  WS-T     PIC X(3).
       01  WS-R     PIC 99.
       01  WS-R-X REDEFINES WS-R PIC XX.
       PROCEDURE DIVISION.
       P-1.
           MOVE FUNCTION MAX (WS-TEXT WS-ALPHA "CAT") TO WS-T
           DISPLAY "MAX      " WS-T
           MOVE FUNCTION MIN (WS-ALPHA WS-TEXT "CAT") TO WS-T
           DISPLAY "MIN      " WS-T
           COMPUTE WS-R = FUNCTION ORD-MAX (WS-TEXT WS-ALPHA)
           DISPLAY "ORD-MAX  " WS-R-X
           COMPUTE WS-R = FUNCTION ORD-MIN (WS-ALPHA WS-TEXT)
           DISPLAY "ORD-MIN  " WS-R-X
           COMPUTE WS-R = FUNCTION SUM (WS-FIVE 3)
           DISPLAY "SUM      " WS-R-X
           COMPUTE WS-R = FUNCTION NUMVAL (" 12")
           DISPLAY "NUMVAL   " WS-R-X
           COMPUTE WS-R = FUNCTION NUMVAL-C ("$34")
           DISPLAY "NUMVAL-C " WS-R-X
           COMPUTE WS-R = FUNCTION NUMVAL-C (WS-CASH WS-MARK)
           DISPLAY "NUMVAL-C " WS-R-X
           STOP RUN.
