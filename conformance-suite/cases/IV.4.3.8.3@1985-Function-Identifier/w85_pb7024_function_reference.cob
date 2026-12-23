      *>--- conformance-case
      *> id: w85_pb7024_function_reference
      *> rules: [1985-GR-IV.4.3.8.3.4-1, 1985-GR-IV.4.3.8.3.4-2,
      *>    1985-GR-IV.4.3.8.4.4-3]
      *> accept: [85, 2002]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024. The program collating sequence is STANDARD-1,
      *> the X3.4-1977 order (§1985:VI.4.5.4 GR4), so every
      *> alphanumeric comparison below orders by the standard's codes:
      *> "1" (code 49) < "5" (53) < "Q" (81). MAX ("AB" "AB ") and
      *> MIN ("AB " "AB") compare equal arguments (the shorter is
      *> padded with spaces), and the leftmost is returned
      *> (§1989:A.2.23.4 RV2, §1989:A.2.27.4 RV2).
      *> §1985:IV.4.3.8.3.4 GR1, the class comes from the definition:
      *> REVLEN=   3 (REVERSE is alphanumeric of the argument's length);
      *> MAXLEN=   2 and MINLEN=   3 (the size of the selected, leftmost
      *> argument); MOD=   3 (integer: 17 mod 5 + 1); NUMVAL=25.00
      *> (numeric: 12.50 * 2); IMAX=+0007 (integer MAX of 3 -8 7).
      *> §1985:IV.4.3.8.3.4 GR2: NEST=+0009 (MAX (MAX (1 9) 4)),
      *> REV2=[ABC       ], EXPR=   2 (MOD (LENGTH ("ABCDEFG") + 3, 4)),
      *> ORDER=LEFT-TO-RIGHT: after RANDOM (11), MEAN (RANDOM (7) RANDOM
      *> RANDOM) sees the first three numbers of seed 7 only when the
      *> arguments are evaluated left to right; the same three numbers
      *> got one by one give the same mean (A.2.35).
      *> §1985:IV.4.3.8.4.4 GR3: A1=Z (S (K) (K:1) with K = 2 and
      *> S (2) = "AZB", item a);
      *> A2=Q and A3=2 (the reference modifier applies to each element
      *> of an ALL subscript: the arguments are the middle characters
      *> 1, Q and 5, of which Q, the second, is the greatest; without
      *> the modifier the arguments would be A1B, CQD and E5F, whose
      *> greatest is E5F, third); A4 (MOVE 3 TO K Z (K) (K:1): K is
      *> stored before Z's subscript and modifier are evaluated, so
      *> position 4 * 2 + 3 = 11 gets 3); B1=ABC4E (item b,
      *> unsubscripted
      *> X (K:1) after K = 4); C1=[ED ] (item c, after the function).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85FREF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD1.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X10 PIC X(10).
       01 W-N4 PIC 9(4).
       01 W-D PIC 99V99.
       01 W-DE PIC Z9.99.
       01 W-S PIC S9(4) SIGN LEADING SEPARATE.
       01 W-R0 PIC V9(15).
       01 W-A PIC V9(15).
       01 W-B PIC V9(15).
       01 W-C PIC V9(15).
       01 W-M1 PIC V9(15).
       01 W-M2 PIC V9(15).
       01 W-DF PIC S9V9(15).
       01 W-N4-E PIC ZZZ9.
       01 W-S-E PIC +9999.
       01 S-TBL.
           02 S PIC X(3) OCCURS 3 TIMES.
       01 Z-TBL.
           02 Z PIC X(4) OCCURS 4 TIMES.
       01 K PIC 9 VALUE 1.
       01 N PIC 9.
       01 N-E PIC Z.
       01 X PIC X(5) VALUE "ABCDE".
       01 R1 PIC X.
       01 R3 PIC X(3).
       PROCEDURE DIVISION.
       P1.
           COMPUTE W-N4 = FUNCTION LENGTH (FUNCTION REVERSE ("ABC")).
           MOVE W-N4 TO W-N4-E.
           DISPLAY "REVLEN=" W-N4-E.
           COMPUTE W-N4 = FUNCTION LENGTH (FUNCTION MAX ("AB" "AB ")).
           MOVE W-N4 TO W-N4-E.
           DISPLAY "MAXLEN=" W-N4-E.
           COMPUTE W-N4 = FUNCTION LENGTH (FUNCTION MIN ("AB " "AB")).
           MOVE W-N4 TO W-N4-E.
           DISPLAY "MINLEN=" W-N4-E.
           COMPUTE W-N4 = FUNCTION MOD (17 5) + 1.
           MOVE W-N4 TO W-N4-E.
           DISPLAY "MOD=" W-N4-E.
           COMPUTE W-D = FUNCTION NUMVAL ("12.50") * 2.
           MOVE W-D TO W-DE.
           DISPLAY "NUMVAL=" W-DE.
           COMPUTE W-S = FUNCTION MAX (3 -8 7).
           MOVE W-S TO W-S-E.
           DISPLAY "IMAX=" W-S-E.
           COMPUTE W-S = FUNCTION MAX (FUNCTION MAX (1 9) 4).
           MOVE W-S TO W-S-E.
           DISPLAY "NEST=" W-S-E.
           MOVE FUNCTION REVERSE (FUNCTION REVERSE ("ABC")) TO W-X10.
           DISPLAY "REV2=[" W-X10 "]".
           COMPUTE W-N4 =
               FUNCTION MOD (FUNCTION LENGTH ("ABCDEFG") + 3, 4).
           MOVE W-N4 TO W-N4-E.
           DISPLAY "EXPR=" W-N4-E.
           COMPUTE W-R0 = FUNCTION RANDOM (11).
           COMPUTE W-M1 = FUNCTION MEAN (FUNCTION RANDOM (7)
               FUNCTION RANDOM FUNCTION RANDOM).
           COMPUTE W-A = FUNCTION RANDOM (7).
           COMPUTE W-B = FUNCTION RANDOM.
           COMPUTE W-C = FUNCTION RANDOM.
           COMPUTE W-M2 = FUNCTION MEAN (W-A W-B W-C).
           COMPUTE W-DF = W-M1 - W-M2.
           IF W-DF < 0.0000001 AND W-DF > -0.0000001
               DISPLAY "ORDER=LEFT-TO-RIGHT"
           ELSE
               DISPLAY "ORDER=OTHER"
           END-IF.
           MOVE "A1B" TO S (1).
           MOVE "C1D" TO S (2).
           MOVE "E5F" TO S (3).
           MOVE 2 TO K.
           MOVE "AZB" TO S (2).
           MOVE S (K) (K:1) TO R1.
           DISPLAY "A1=" R1.
           MOVE "CQD" TO S (2).
           MOVE FUNCTION MAX (S (ALL) (2:1)) TO R1.
           DISPLAY "A2=" R1.
           COMPUTE N = FUNCTION ORD-MAX (S (ALL) (2:1)).
           MOVE N TO N-E.
           DISPLAY "A3=" N-E.
           MOVE ALL "." TO Z-TBL.
           MOVE 1 TO K.
           MOVE 3 TO K Z (K) (K:1).
           DISPLAY "A4=" Z-TBL.
           MOVE 1 TO K.
           MOVE 4 TO K X (K:1).
           DISPLAY "B1=" X.
           MOVE FUNCTION REVERSE ("ABCDE") (1:2) TO R3.
           DISPLAY "C1=[" R3 "]".
           STOP RUN.
