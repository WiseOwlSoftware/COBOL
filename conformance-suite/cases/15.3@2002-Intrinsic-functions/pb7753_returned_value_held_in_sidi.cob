*>--- conformance-case
*> id: pb7753_returned_value_held_in_sidi
*> rules: [2002-RV-15.3.1-p3, 2014-RV-15.4.1-p3]
*> accept: [2002, 2014]
*> requires: [A.3-3, arithmetic-standard-2002]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7753 - the same rule under ARITHMETIC IS STANDARD.
*>
*>   2002 15.3.1: "When standard arithmetic is in effect, the returned value
*>   for numeric and integer functions is contained in a temporary standard
*>   intermediate data item"; 2014 15.4.1 says it of standard arithmetic too.
*>   That item keeps 32 digits, and a longer value is cut to them (2002
*>   8.8.1.3.1.1).
*>
*>   S, S2 and U hold their whole 16-byte containers (13.18.60.4 GR12):
*>   S = -2**127, S2 = S + 1, U = 15 * 2**124, each of 39 digits.  V's
*>   container reaches (2**127 - 1) / 10**9.
*>   INTEGER(S), MIN and LOWEST-ALGEBRAIC(S) drop 4105728:
*>   -...880000000.  INTEGER(U), MAX and ABS(U) drop 2698240:
*>   ...280000000.  HIGHEST-ALGEBRAIC(U) drops 8211455: ...760000000.
*>   HIGHEST-ALGEBRAIC(V) = ...715.884105727 is ...715.88.
*>   A MOVE is no arithmetic statement, so the rounding to 31 digits for a
*>   resultant-identifier (2002 8.8.1.3.1.3 situation 3) does not apply.
*>   Each line fails if the exact digits, or the 34 of standard-decimal
*>   arithmetic, reach it; the DISPLAY of a value past 2**127 fails if its
*>   leading digit is cut.  ORD-MAX and ORD-MIN compare the 32-digit items
*>   (situation 1), where S and S2 are equal: the leftmost (15.58.3 RV3).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7753B.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 S PIC S9(19) COMP-5.
01 GX REDEFINES G PIC X(16).
01 G2.
   05 S2 PIC S9(19) COMP-5.
01 G2X REDEFINES G2 PIC X(16).
01 H.
   05 U PIC 9(19) COMP-5.
01 HX REDEFINES H PIC X(16).
01 R PIC S9(19) COMP-5.
01 Q PIC 9(19) COMP-5.
01 V PIC S9(22)V9(9) COMP-5.
01 A PIC X(40).
PROCEDURE DIVISION.
MAIN.
    MOVE X"80000000000000000000000000000000" TO GX
    MOVE X"80000000000000000000000000000001" TO G2X
    MOVE X"F0000000000000000000000000000000" TO HX
    DISPLAY "S " S
    DISPLAY "S2 " S2
    DISPLAY "U " U
    MOVE FUNCTION INTEGER(S) TO R
    DISPLAY "MOVE INTEGER S " R
    MOVE FUNCTION INTEGER(S) TO A
    DISPLAY "MOVE INTEGER S TO X " A
    MOVE FUNCTION INTEGER(U) TO Q
    DISPLAY "MOVE INTEGER U " Q
    MOVE FUNCTION MIN(1 S) TO R
    DISPLAY "MOVE MIN " R
    MOVE FUNCTION MAX(1 U) TO Q
    DISPLAY "MOVE MAX " Q
    MOVE FUNCTION HIGHEST-ALGEBRAIC(U) TO Q
    DISPLAY "MOVE HIGHEST U " Q
    MOVE FUNCTION LOWEST-ALGEBRAIC(S) TO R
    DISPLAY "MOVE LOWEST S " R
    MOVE FUNCTION HIGHEST-ALGEBRAIC(V) TO V
    DISPLAY "MOVE HIGHEST V " V
    DISPLAY "INTEGER S " FUNCTION INTEGER(S)
    DISPLAY "INTEGER U " FUNCTION INTEGER(U)
    DISPLAY "MIN " FUNCTION MIN(S 1)
    DISPLAY "MAX " FUNCTION MAX(1 U)
    DISPLAY "ABS U " FUNCTION ABS(U)
    DISPLAY "HIGHEST U " FUNCTION HIGHEST-ALGEBRAIC(U)
    IF FUNCTION ORD-MAX(S S2) = 1
        DISPLAY "ORD-MAX 1"
    ELSE
        DISPLAY "ORD-MAX 2"
    END-IF
    IF FUNCTION ORD-MIN(S2 S) = 1
        DISPLAY "ORD-MIN 1"
    ELSE
        DISPLAY "ORD-MIN 2"
    END-IF
    STOP RUN.
