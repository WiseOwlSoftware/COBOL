*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: intrinsic_max_collating
*> rules: [RV-15.59.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> CA23 (CONFORMANCE-FIX-QUEUE): FUNCTION MAX/MIN/ORD-MAX/ORD-MIN determine the greatest/least by the
      *> 8.8.4.2 relation-condition rules (15.59.4 r1 ...), which use the current alphanumeric PROGRAM COLLATING
      *> SEQUENCE (8.8.4.2.7). Pre-fix they compared with raw code-unit order (string.CompareOrdinal), so MAX
      *> DISAGREED with the program's own relation conditions under a non-default PCS. Under ALPHABET AL (Z lowest
      *> ... A highest), 'A' collates ABOVE 'Z', so MAX(A Z) = "A" and the relation prints A-GT-Z.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CA23.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XX PROGRAM COLLATING SEQUENCE AL.
       SPECIAL-NAMES. ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "A".
       01 Z PIC X VALUE "Z".
       PROCEDURE DIVISION.
           DISPLAY "MAX=" FUNCTION MAX(A Z).
           IF A > Z DISPLAY "A-GT-Z" ELSE DISPLAY "Z-GT-A" END-IF.
           GOBACK.
END PROGRAM CA23.
*>--- test
*> id: pb4622_selection_lands_the_selected_argument_kind_below_2002
*> rules: [RV-15.59.4-1]
*> portable: unverified
*>---
      *> kb/Work PB4622 (review round 1, R1-2): the refused twin of pb4622_selection_lands_the_selected_argument_kind. USAGE FLOAT-LONG is a
      *> COBOL-2002 introduction, so below 2002 the data description is refused and no float item exists to select among.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4622SLB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ZF   USAGE FLOAT-LONG VALUE 0.
       01 FUN  PIC S9(3) VALUE -6.
       01 R    PIC 9V9(6).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION MAX (ZF FUNCTION EXP10 (FUN))
           STOP RUN.
       END PROGRAM PB4622SLB.
*>--- test
*> id: pb4730_mixed_selection_below_2002
*> rules: [RV-15.59.4-1]
*> portable: unverified
*>---
      *> kb/Work PB4730: the refused twin of pb4730_mixed_selection_keeps_a_float_items_content. USAGE FLOAT-LONG and the
      *> floating-point literal 2.5E+40 are COBOL-2002 introductions, so below 2002 the data description is refused and no
      *> float item exists to select among beside a fixed-point item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4730BLW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X5   PIC 9(5).
       01 ONE  PIC 9 VALUE 1.
       01 DP   USAGE FLOAT-LONG VALUE 2.5E+40.
       PROCEDURE DIVISION.
           MOVE FUNCTION MAX (DP ONE) TO X5
           STOP RUN.
       END PROGRAM PB4730BLW.
*>--- test
*> id: pb4622_selection_lands_the_selected_argument_kind
*> rules: [RV-15.59.4-1, RV-15.61.4-1, RV-15.63.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4622, PB4730 (review round 1, R1-2 and R1-3): MAX, MIN and an odd-count MEDIAN return the CONTENT of the selected
      *> argument, and the selected argument lands as the KIND of value it is.
      *>
      *> ISO 15.59.4 r1: "The returned value is the content of the argument-1 having the greatest value." (cite.py: OK 15.59.4 1)),
      *> MIN 15.63.4 r1 ("the least value"), MEDIAN 15.61.1 ("returns the content of the argument whose value is the middle value").
      *> Two kinds of binary64 meet in a list. A float ITEM (USAGE FLOAT-LONG) holds a binary64 that is an exact binary fraction and lands
      *> by that exact value (14.6.8.2 r4). An engine's APPROXIMATION - FUNCTION EXP10 (-6), whose value no finite decimal spells
      *> (15.4.1: "an implementor-defined approximation of the value of that expression", cite.py: OK 15.4.1) - lands in a fixed-point
      *> receiver by its shortest round-trip decimal, 0.000001 (docs/CONFORMANCE.md DOC-A.1-92), and in a floating-point receiver as the
      *> binary64 itself. Which argument is selected is a run-time fact, so the selected value must keep its own kind.
      *>   A  EXP10 (-6) alone into PIC 9V9(6): 0.000001 (the control).
      *>   B  MAX (ZF EXP10 (-6)) selects the approximation (ZF is 0): 0.000001 by COMPUTE and by MOVE; MIN (DQ EXP10 (-6)) selects it
      *>      (DQ is 0.5); the odd MEDIAN (ZF EXP10 (-6) DQ) is the middle value, the approximation. The exact binary expansion of the
      *>      approximation, 9.99999999999999954748E-7, stores 0.000000 in 6 places, the wrong landing.
      *>   C  MAX (DQ EXP10 (-6)) selects the float item: 0.500000.
      *>   D  A float receiver gets the selected float item's content whole, whatever the other arguments are (the SDIDI's 34 digits of
      *>      DP = 2.5E+40, exactly 25000000000000000155002161260194579873792, sit below the binary64 and truncate one below it):
      *>      MAX (DP ONE), MIN (DP 1.0E+50), the odd MEDIAN (DP ONE 1.0E+50) and MAX (DT ZERO) with DT = 0.1 all store the item (EQ).
      *>   E  An approximation selected beside a float item lands in a floating-point receiver as that binary64 (EXP10 (-3) is the double
      *>      nearest 0.001, which lies ABOVE 0.001, so its decimal truncated lands one binary64 below it): EQ.
      *>   F  A binary32 receiver rounds the exact value once: 0.1 (the binary64 0.1000000000000000055511151231257827...) truncates
      *>      to the binary32 0.0999999940395355224609375 and rounds to 0.100000001490116119384765625 (Python struct), shown at 12 places.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4622SEL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ZF   USAGE FLOAT-LONG VALUE 0.
       01 DQ   USAGE FLOAT-LONG VALUE 0.5.
       01 DP   USAGE FLOAT-LONG VALUE 2.5E+40.
       01 DT   USAGE FLOAT-LONG VALUE 0.1.
       01 DS   USAGE FLOAT-LONG VALUE 0.0001.
       01 AF   USAGE FLOAT-LONG.
       01 AB   USAGE FLOAT-SHORT.
       01 FUN  PIC S9(3) VALUE -6.
       01 FUN3 PIC S9(3) VALUE -3.
       01 ONE  PIC 9 VALUE 1.
       01 R    PIC 9V9(6).
       01 R2   PIC 9V9(6).
       01 S12  PIC 9V9(12).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION EXP10 (FUN)
           DISPLAY "A  " R
           COMPUTE R = FUNCTION MAX (ZF FUNCTION EXP10 (FUN))
           DISPLAY "B1 " R
           MOVE FUNCTION MAX (ZF FUNCTION EXP10 (FUN)) TO R2
           DISPLAY "B2 " R2
           COMPUTE R = FUNCTION MIN (DQ FUNCTION EXP10 (FUN))
           DISPLAY "B3 " R
           COMPUTE R = FUNCTION MEDIAN (ZF FUNCTION EXP10 (FUN) DQ)
           DISPLAY "B4 " R
           COMPUTE R = FUNCTION MAX (DQ FUNCTION EXP10 (FUN))
           DISPLAY "C  " R
           COMPUTE AF = FUNCTION MAX (DP ONE)
           IF AF = DP DISPLAY "D1 EQ" ELSE DISPLAY "D1 NE" END-IF
           COMPUTE AF = FUNCTION MIN (DP 1.0E+50)
           IF AF = DP DISPLAY "D2 EQ" ELSE DISPLAY "D2 NE" END-IF
           COMPUTE AF = FUNCTION MEDIAN (DP ONE 1.0E+50)
           IF AF = DP DISPLAY "D3 EQ" ELSE DISPLAY "D3 NE" END-IF
           COMPUTE AF = FUNCTION MAX (DT 0)
           IF AF = DT DISPLAY "D4 EQ" ELSE DISPLAY "D4 NE" END-IF
           COMPUTE AF = FUNCTION MAX (DS FUNCTION EXP10 (FUN3))
           IF AF = FUNCTION EXP10 (FUN3) DISPLAY "E  EQ" ELSE DISPLAY "E  NE" END-IF
           COMPUTE AB = FUNCTION MAX (DT 0)
           MOVE AB TO S12
           DISPLAY "F1 " S12
           COMPUTE AB ROUNDED = FUNCTION MAX (DT 0)
           MOVE AB TO S12
           DISPLAY "F2 " S12
           GOBACK.
       END PROGRAM PB4622SEL.
*>--- test
*> id: pb4730_mixed_selection_keeps_a_float_items_content
*> rules: [RV-15.59.4-1, RV-15.61.4-1, RV-15.63.4-1, DOC-A.1-123, DOC-A.1-179]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4730: MAX, MIN and an odd-count MEDIAN select among their arguments and return the CONTENT of the selected one,
      *> every digit of it, whatever the other arguments are.
      *>
      *> ISO 15.59.4 r1: "The returned value is the content of the argument-1 having the greatest value." (cite.py: OK 15.59.4 1)),
      *> MIN 15.63.4 r1 ("the least value"), MEDIAN 15.61.1: "returns the content of the argument whose value is the middle value".
      *> A float ITEM's content is its binary64, an exact binary fraction: DP = FLOAT-LONG 2.5E+40 is exactly
      *> 25000000000000000155002161260194579873792 (41 digits; Python Decimal(float)), so MOVE DP TO X5 keeps the five low
      *> integer digits, 73792 (14.6.8.2 r4: zero fill or truncation on either end). A list that MIXES the float item with a
      *> fixed-point one (ONE) selects the same content: the SDIDI's 34 digits of DP end in seven zeros and stored 00000.
      *>   A  MAX (DP ONE) selects DP, MEDIAN (DP ONE DP) selects DP's content (the middle of ONE, DP, DP), MAX (ONE DP) too;
      *>      each MOVEs 73792 into a PIC 9(5), as MOVE DP does (reference line R); one MOVE into two receivers stores 73792 in both.
      *>   B  MIN (DP ONE) selects ONE: 00001 (the selection is by value, not by the float's carrier).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4730MIXSEL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X5   PIC 9(5).
       01 Y5   PIC 9(5).
       01 ONE  PIC 9 VALUE 1.
       01 DP   USAGE FLOAT-LONG VALUE 2.5E+40.
       PROCEDURE DIVISION.
           MOVE DP TO X5
           DISPLAY "R  " X5
           MOVE FUNCTION MAX (DP ONE) TO X5
           DISPLAY "A1 " X5
           MOVE FUNCTION MAX (ONE DP) TO X5
           DISPLAY "A2 " X5
           MOVE FUNCTION MEDIAN (DP ONE DP) TO X5
           DISPLAY "A3 " X5
           MOVE FUNCTION MAX (DP ONE) TO X5 Y5
           DISPLAY "A4 " X5 " " Y5
           MOVE FUNCTION MIN (DP ONE) TO X5
           DISPLAY "B1 " X5
           GOBACK.
       END PROGRAM PB4730MIXSEL.
*>--- test
*> id: pb65_selection_mixed_carriers
*> rules: [RV-15.59.4-1, RV-15.61.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB65 (RV-15.59.4-1 D2). ISO §2023:15.59.4 RV1 / §2023:15.63.4 RV1: the
      *> returned value of MAX / MIN "is the CONTENT of the argument-1 having
      *> the greatest [least] value", the comparisons "made according to the
      *> rules for simple conditions"; §2023:15.61.4 RV1: MEDIAN over an odd count is
      *> "the content of the argument-1 that is the middle value" (even: the
      *> arithmetic mean of the two middle values); §2023:15.71 / §2023:15.72 ORD-MAX /
      *> ORD-MIN return the ordinal position. None carries an equivalent
      *> arithmetic expression, so §2023:15.4.1's native latitude over the
      *> representation of the returned value never reaches the VALUE. A MIXED
      *> list — a FLOAT-LONG beside a fixed-point item, conforming per §2023:8.5.2.1
      *> Table 2 (both class numeric) — used to route the WHOLE call through
      *> binary64: MAX(F1 N1) with N1 = 999999999999999999 returned 13 (1e18 →
      *> FromDouble at scale 9 → the modular store), MAX(D9 F1) corrupted the
      *> last digit, MEDIAN(F1 N1 N2) returned 0. Now the selected argument is
      *> delivered from its own carrier through the SDIDI (exact for a fixed
      *> item; a float through the §2023:8.8.1.5.1 conversion). An all-float list
      *> keeps its double (its content), an all-fixed list its exact lane.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB65MIXSEL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F1  USAGE FLOAT-LONG VALUE 1.0.
       01 F2  USAGE FLOAT-LONG VALUE 2.5.
       01 N1  PIC 9(18) VALUE 999999999999999999.
       01 N2  PIC 9(18) VALUE 999999999999999998.
       01 N0  PIC 9(18) VALUE 1.
       01 D9  PIC 9(9)V9(9) VALUE 123456789.123456789.
       01 R18 PIC 9(18).
       01 R19 PIC 9(18)V9.
       01 R9  PIC 9(9)V9(9).
       01 RFL USAGE FLOAT-LONG.
       01 O   PIC 99.
       PROCEDURE DIVISION.
           MOVE FUNCTION MAX(F1 N1) TO R18.
           DISPLAY "T1 MAX(F1 N1)=" R18.
           MOVE FUNCTION MIN(F1 N1) TO R18.
           DISPLAY "T2 MIN(F1 N1)=" R18.
           MOVE FUNCTION MAX(D9 F1) TO R9.
           DISPLAY "T3 MAX(D9 F1)=" R9.
           MOVE FUNCTION MIN(D9 F2) TO R9.
           DISPLAY "T4 MIN(D9 F2)=" R9.
           COMPUTE O = FUNCTION ORD-MAX(F1 N1 N0).
           DISPLAY "T5 ORD-MAX=" O.
           COMPUTE O = FUNCTION ORD-MIN(N1 F1 N0).
           DISPLAY "T6 ORD-MIN=" O.
           MOVE FUNCTION MAX(F1 F2) TO RFL.
           DISPLAY "T7 MAX(F1 F2)=" RFL.
           MOVE FUNCTION MAX(N1 N0) TO R18.
           DISPLAY "T8 MAX(N1 N0)=" R18.
           IF FUNCTION MAX(F1 N1) = N1 DISPLAY "T9 EQ" ELSE DISPLAY "T9 NE" END-IF.
           COMPUTE R18 = FUNCTION MAX(F1 N1) - 1.
           DISPLAY "T10 MAX - 1=" R18.
           MOVE FUNCTION MEDIAN(F1 N1 N2) TO R18.
           DISPLAY "T11 MEDIAN(F1 N1 N2)=" R18.
           MOVE FUNCTION MEDIAN(F1 N1 N2 N2) TO R19.
           DISPLAY "T12 MEDIAN(F1 N1 N2 N2)=" R19.
           MOVE FUNCTION MEDIAN(N1 N2 5) TO R18.
           DISPLAY "T13 MEDIAN(N1 N2 5)=" R18.
           GOBACK.
END PROGRAM PB65MIXSEL.
*>--- test
*> id: pb3839_max_min_round_once
*> rules: [RV-15.59.4-1, RV-15.63.4-1, GR-14.7.4.3-3, GR-14.7.4.3-5, GR-14.7.4.3-8, GR-14.7.4.3-9, GR-14.7.4.3-10]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> PB3839 (sibling sweep) - MAX AND MIN RETURN THE CONTENT OF AN ARGUMENT, SO THEIR VALUE DOES NOT DEPEND ON THE
      *> RECEIVER EITHER. 15.59.4 r1: "The returned value is the content of the argument-1 having the greatest value";
      *> 15.63.4 r1 the least. The receiving statement then rounds that content ONCE, "relative to the size provided for
      *> the resultant identifier" (14.7.4.1) and by the ROUNDED phrase it wrote (14.7.4.3 r3, r5, r8, r9, r10) - and by
      *> TRUNCATION when it wrote none (r2). Before PB3839 the selected value was first truncated at the RECEIVER's scale
      *> and the receiver's mode then rounded the truncation, so MAX(0.12345 0.1) into a PIC 9V99 ROUNDED MODE
      *> AWAY-FROM-ZERO stored 0.12 (the value 0.12000... has nothing to round away from zero) where the rule owes the
      *> one rounding of 0.12345: 0.13.
      *> A: every mode that distinguishes the exact value from its truncation, both signs, MAX and MIN.
      *> B: a receiver with MORE places than the argument scale and one with FEWER (the cap never loses a digit the
      *>    receiver can hold). C: a 24-digit integer argument beside a 15-place one - the wide selected value still
      *>    reaches a PIC 9(24) receiver whole, and the 0.5 selected by MIN rounds to 1 there (nearest-away, r4).
      *> D: a receiver WIDE enough that its Int128 landing headroom (38 less its integer digits) is below the arguments'
      *>    common scale - 24 integer digits leave 14 places for a 15-place argument, 30 integer digits leave 8 for a
      *>    9-place one. The selected 0.000000000000001 (resp. 0.000000001) must still reach the receiver's ROUNDED phrase
      *>    whole (review R1-1): AWAY-FROM-ZERO and TOWARD-GREATER owe 0.1, TOWARD-LESSER of the negative owes -0.1, and
      *>    the unrounded statement truncates to 0.0 - the same value a narrow receiver gets (A, B).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3839MAXMIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R2   PIC S9V99      SIGN LEADING SEPARATE.
       01 R0   PIC S9(3)      SIGN LEADING SEPARATE.
       01 R9   PIC S9V9(9)    SIGN LEADING SEPARATE.
       01 RB   PIC 9(24).
       01 A    PIC S9V9(8)    VALUE 0.12345.
       01 B    PIC S9V9(8)    VALUE 0.1.
       01 C    PIC S9V9(8)    VALUE 0.10000001.
       01 NA   PIC S9V9(8)    VALUE -0.12345.
       01 BIG  PIC 9(24)      VALUE 123456789012345678901234.
       01 SM   PIC 9V9(15)    VALUE 0.5.
       01 TINY15 PIC 9V9(15)   VALUE 0.000000000000001.
       01 TINY9  PIC 9V9(9)    VALUE 0.000000001.
       01 NTINY  PIC S9V9(15)  VALUE -0.000000000000001.
       01 ONE    PIC 9         VALUE 1.
       01 ZERO0  PIC S9        VALUE 0.
       01 W24    PIC 9(24)V9.
       01 W30    PIC 9(30)V9.
       01 WS24   PIC S9(24)V9  SIGN LEADING SEPARATE.
       PROCEDURE DIVISION.
           COMPUTE R2 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION MAX(A B).
           DISPLAY "A1=" R2.
           COMPUTE R2 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION MAX(C B).
           DISPLAY "A2=" R2.
           COMPUTE R2 ROUNDED MODE TOWARD-GREATER = FUNCTION MAX(C B).
           DISPLAY "A3=" R2.
           COMPUTE R2 ROUNDED MODE TOWARD-LESSER = FUNCTION MIN(NA B).
           DISPLAY "A4=" R2.
           COMPUTE R2 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION MIN(NA B).
           DISPLAY "A5=" R2.
           COMPUTE R2 ROUNDED MODE NEAREST-EVEN = FUNCTION MAX(A B).
           DISPLAY "A6=" R2.
           COMPUTE R2 ROUNDED MODE TRUNCATION = FUNCTION MAX(A B).
           DISPLAY "A7=" R2.
           COMPUTE R2 = FUNCTION MAX(A B).
           DISPLAY "A8=" R2.
           COMPUTE R2 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION MAX(A B) + 0.
           DISPLAY "A9=" R2.
           COMPUTE R0 ROUNDED = FUNCTION MAX(12.5 B).
           DISPLAY "B1=" R0.
           COMPUTE R9 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION MIN(C 0.12345678901).
           DISPLAY "B2=" R9.
           COMPUTE RB = FUNCTION MAX(BIG SM).
           DISPLAY "C1=" RB.
           COMPUTE RB ROUNDED = FUNCTION MIN(BIG SM).
           DISPLAY "C2=" RB.
           MOVE FUNCTION MAX(A B) TO R2.
           DISPLAY "C3=" R2.
           COMPUTE W24 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION MAX(TINY15 ZERO0).
           DISPLAY "D1=" W24.
           COMPUTE W24 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION MIN(TINY15 ONE).
           DISPLAY "D2=" W24.
           COMPUTE W30 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION MAX(TINY9 ZERO0).
           DISPLAY "D3=" W30.
           COMPUTE W30 ROUNDED MODE TOWARD-GREATER = FUNCTION MIN(TINY9 ONE).
           DISPLAY "D4=" W30.
           COMPUTE W24 = FUNCTION MAX(TINY15 ZERO0).
           DISPLAY "D5=" W24.
           COMPUTE WS24 ROUNDED MODE TOWARD-LESSER = FUNCTION MIN(NTINY ZERO0).
           DISPLAY "D6=" WS24.
           COMPUTE WS24 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION MIN(NTINY ZERO0) * 1.
           DISPLAY "D7=" WS24.
           GOBACK.
       END PROGRAM PB3839MAXMIN.
*>--- test
*> id: pb65_selection_alignment
*> rules: [RV-15.59.4-1, RV-15.63.4-1, RV-15.63.4-2, RV-15.71.4-2, RV-15.72.4-2, RV-15.72.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:8.8.4.2.4 / §2023:15.59 / §2023:15.63 / §2023:15.71 / §2023:15.72 — comparison and selection at 39 ALIGNED
      *> digits (fix-queue PB65). BIGV (PIC 9(24)) and SMLV (PIC 9V9(15)) align to 24+15 = 39 digits,
      *> past the Int128 intermediate: the old common-scale alignment WRAPPED silently, so
      *> IF BIGV > SMLV answered FALSE and FUNCTION MIN returned a NEGATIVE value — the content of NO
      *> argument, against §2023:15.63.4 RV1's "the returned value is the content of the argument-1 having
      *> the least value". Now: comparisons ride the exact non-widening CobolNum.Compare (sign split +
      *> the overflow-means-greater magnitude trick), selection compares each argument AT ITS OWN
      *> SCALE, and only the selected value rescales — to the receiver's scale with store semantics.
      *> Derivations: BIGV > SMLV true · MIN = SMLV (2e23 vs 1e-15) · MAX into 9(24) = BIGV exactly ·
      *> MIN into 9V9(15) = SMLV's image · ORD-MIN = 2, ORD-MAX = 1 (§2023:15.71.4/§2023:15.72.4 RV2 ordinals).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB65SEL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIGV PIC 9(24)    VALUE 200000000000000000000000.
       01 SMLV PIC 9V9(15)  VALUE 0.000000000000001.
       01 RM   PIC 9V9(15).
       01 RB   PIC 9(24).
       01 O1   PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           IF BIGV > SMLV DISPLAY "GT=OK" ELSE DISPLAY "GT=BAD" END-IF
           IF SMLV < BIGV DISPLAY "LT=OK" ELSE DISPLAY "LT=BAD" END-IF
           IF FUNCTION MIN(BIGV SMLV) = SMLV
               DISPLAY "MN=OK" ELSE DISPLAY "MN=BAD" END-IF
           COMPUTE RB = FUNCTION MAX(BIGV SMLV)
           DISPLAY "CB=" RB
           COMPUTE RM = FUNCTION MIN(BIGV SMLV)
           DISPLAY "CM=" RM
           COMPUTE O1 = FUNCTION ORD-MIN(BIGV SMLV)
           DISPLAY "OM=" O1
           COMPUTE O1 = FUNCTION ORD-MAX(BIGV SMLV)
           DISPLAY "OX=" O1
           GOBACK.
END PROGRAM PB65SEL.
*>--- test
*> id: max_min_leftmost_tie
*> rules: [RV-15.59.4-2, FMT-15.59.2, FMT-15.63.2]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> ISO §2023:15.59 MAX / §2023:15.63 MIN — the leftmost-tie returned-value rule and the { argument-1 } …
      *> repetition both general formats declare (§2023:15.59.2, §2023:15.63.2).
      *> §2023:15.59.4 RV1: comparisons follow §2023:8.8.4.2 simple relation conditions, so alphanumeric operands
      *> of unequal size compare as if the shorter were space-padded — "AB " and "AB" are EQUAL.
      *> §2023:15.59.4 RV2: "the content of the argument-1 returned is the leftmost argument-1 having that
      *> value." §2023:15.59.4 RV3: "the size of the returned value is the same as the size of the selected
      *> argument-1." So MAX("AB " "AB") selects the 3-char leftmost, MAX("AB" "AB ") the 2-char one,
      *> and a tie AWAY from first position (MAX("A" "B " "B")) selects position 2 (size 2).
      *> FUNCTION LENGTH proves each selected size; the integer legs prove the … repetition with three
      *> arguments through both functions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXMINTIE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L   PIC 9.
       01 I2  PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION LENGTH(FUNCTION MAX("AB " "AB")) TO L
           DISPLAY "L1=" L
           MOVE FUNCTION LENGTH(FUNCTION MAX("AB" "AB ")) TO L
           DISPLAY "L2=" L
           MOVE FUNCTION LENGTH(FUNCTION MAX("A" "B " "B")) TO L
           DISPLAY "L3=" L
           DISPLAY "C1=[" FUNCTION MAX("AB " "AB") "]"
           MOVE FUNCTION MAX(11 3 7) TO I2
           DISPLAY "MX=" I2
           MOVE FUNCTION MIN(11 3 7) TO I2
           DISPLAY "MN=" I2
           GOBACK.
END PROGRAM MAXMINTIE.
