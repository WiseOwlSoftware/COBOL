*>--- conformance-case
*> id: pb7753_returned_value_held_in_sdidi
*> rules: [2014-RV-15.4.1-p3, RV-15.4.1-p3]
*> accept: [2014]
*> requires: [2014-A.3-3]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7753 - whatever reads it, a function's returned value is the
*>   one its temporary holds.
*>
*>   15.4.1: "When standard-decimal arithmetic or standard-binary arithmetic
*>   is in effect, the returned value for numeric and integer functions is
*>   contained in a temporary standard data item in the intermediate form
*>   defined for the arithmetic mode in effect" (2014 has the same sentence
*>   and names standard arithmetic too).  The standard-decimal intermediate
*>   data item keeps 34 digits (8.8.1.5.2 NOTE 2), and the default
*>   INTERMEDIATE ROUNDING is NEAREST-AWAY-FROM-ZERO.
*>
*>   S, S2 and U hold their whole 16-byte containers (13.18.60.4 GR12):
*>   S = -2**127, S2 = S + 1, U = 15 * 2**124, each of 39 digits.  V's
*>   container reaches (2**127 - 1) / 10**9.
*>   INTEGER(S) drops 05728: -...884100000.  INTEGER(U) drops 98240 and
*>   rounds away: ...282700000.  MIN and MAX return the content of an
*>   argument (15.59.4, 15.63.4 RV1), held in the same item.
*>   HIGHEST-ALGEBRAIC(U) is 2**128 - 1 = ...768211455, held as
*>   ...768200000; the NOTE of 15.43.1 says the returned value's form
*>   follows the mode of arithmetic and sends the exact extreme to SET.
*>   HIGHEST-ALGEBRAIC(V) = ...715.884105727 is held as ...715.8841.
*>   Each MOVE line fails if the exact 39 digits reach the receiver, and
*>   each DISPLAY line if DISPLAY shows another value than MOVE stores or
*>   cuts the leading digit of a value past 2**127.
*>   ORD-MAX and ORD-MIN compare "according to the rules for simple
*>   conditions" (15.71.4, 15.72.4): each operand converted to the SDIDI
*>   (8.8.4.2.4), where S and S2 are equal, so the leftmost is the answer.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7753A.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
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
