      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4792_alignment_with_an_unbounded_argument_leaves_the_carrier_85
      *> rules: [RV-15.88.4-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4792: the refused twin of pb4792_alignment_with_an_unbounded_argument_leaves_the_carrier. The program is witnessed
      *> against items of 19 to 31 digits, which COBOL-2002 introduced (ISO 8.3.3.3.2), so under --std 85 it is refused at the item and
      *> the lane is never reached.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4792AL85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D  PIC 9(19) VALUE 1000000000000000001.
       01 F  PIC 9V9(30) VALUE 1.010000000000000000000000000000.
       01 R1 PIC 9(19)V999.
       PROCEDURE DIVISION.
           COMPUTE R1 = FUNCTION SUM (FUNCTION INTEGER (D) F)
           DISPLAY "S1 " R1
           STOP RUN.
       END PROGRAM PB4792AL85.
      *>--- test
      *> id: pb4826_a_bounded_list_leaving_the_carrier_is_the_exact_value_85
      *> rules: [RV-15.88.4-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4826: the refused twin of pb4826_a_bounded_list_leaving_the_carrier_is_the_exact_value. The program is witnessed
      *> against items of 26 to 31 digits, which COBOL-2002 introduced (ISO 8.3.3.3.2), so under --std 85 it is refused at the item and
      *> the lane is never reached.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4826BN85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 12345678901234567890123456.
       01 B PIC V9(9) VALUE 0.004999999.
       01 R PIC 9(26)V99.
       PROCEDURE DIVISION.
           COMPUTE R ROUNDED = FUNCTION SUM (A B)
           DISPLAY "S1 " R
           STOP RUN.
       END PROGRAM PB4826BN85.
      *>--- test
      *> id: pb4860_a_whole_value_argument_keeps_its_value_in_a_list_that_leaves_the_carrier_85
      *> rules: [RV-15.88.4-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4860: the refused twin of pb4860_a_whole_value_argument_keeps_its_value_in_a_list_that_leaves_the_carrier. The program
      *> is witnessed against items of 26 to 31 digits, which COBOL-2002 introduced (ISO 8.3.3.3.2), so under --std 85 it is refused at
      *> the item and the lane is never reached.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4860NS85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 12345678901234567890123456.
       01 B PIC V9(9) VALUE 0.004999999.
       01 Z PIC V9 VALUE 0.
       01 R PIC 9(26)V99.
       PROCEDURE DIVISION.
           COMPUTE R ROUNDED = FUNCTION SUM (FUNCTION SUM (A B) Z)
           DISPLAY "S1 " R
           STOP RUN.
       END PROGRAM PB4860NS85.
      *>--- test
      *> id: pb4923_arithmetic_over_a_nested_selection_of_a_float_is_binary64_below_2002
      *> rules: [RV-15.88.4-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4923: the refused twin of pb4923_arithmetic_over_a_nested_selection_of_a_float_is_binary64. USAGE
      *> FLOAT-LONG is a COBOL-2002 introduction, so below 2002 the data description is refused and no float item exists.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4923ARB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-LONG VALUE 0.1.
       01 M PIC 9V9(20) VALUE 0.5.
       01 M2 PIC 9V9(20) VALUE 0.05.
       PROCEDURE DIVISION.
           DISPLAY "S1 " FUNCTION SUM (FUNCTION MAX (F M2) M)
           STOP RUN.
       END PROGRAM PB4923ARB.
      *>--- test
      *> id: pb4980_a_function_over_a_nested_selection_is_the_same_for_every_receiver_85
      *> rules: [RV-15.88.4-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4980: the refused twin of
      *> pb4980_a_function_over_a_nested_selection_is_the_same_for_every_receiver. The program is witnessed
      *> against an item of 31 digits, which COBOL-2002 introduced (ISO 8.3.3.3.2), so under --std 85 it is
      *> refused at the item and the lane is never reached.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4980NS85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q1 PIC 9V9(25).
       01 Q2 PIC 9V9(25).
       01 TB.
          05 T PIC 9(31) OCCURS 3 VALUE 0.
       PROCEDURE DIVISION.
           MOVE FUNCTION ANNUITY (FUNCTION MEDIAN (T (ALL)) 3)
               TO Q1 Q2
           DISPLAY "MEDT " Q1 " " Q2
           STOP RUN.
       END PROGRAM PB4980NS85.
      *>--- test
      *> id: pb4923_arithmetic_over_a_nested_selection_of_a_float_is_binary64
      *> rules: [RV-15.88.4-1, RV-15.60.4-1, RV-15.62.4-1, RV-15.76.4-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4923: MAX and MIN return "the content of the argument" they select (ISO 15.59.4 1), 15.63.4 1)), so a nested
      *> selection that selected a float item returns that binary64, and SUM, MEAN, MIDRANGE and RANGE of it, like an arithmetic
      *> expression over it, are evaluated in binary64 under native arithmetic (15.4.1: "an implementor-defined approximation of
      *> the value of that expression"; docs/CONFORMANCE.md DOC-A.1-92b), exactly as they are for the float item written
      *> directly. Which argument the nested call selects is a run-time fact; the exact lane took the nested value's kind from
      *> nothing and summed the float's 55-place expansion, 0.60000000000000000555 where F + M is the double 0.6.
      *> F = the double of 0.1, M2 = 0.05, M = 0.5, N = 0.7; R is truncated at 20 places (no ROUNDED). Values by Python floats:
      *>   S1  SUM (MAX (F M2) M):  MAX selects F, so 0.1 + 0.5 = 0.6;  S2 COMPUTE: the double 0.6 is 0.59999999999999997779
      *>   E1  MEAN: (0.1 + 0.5) / 2 = 0.3;  E2: the double 0.3 is 0.29999999999999998889
      *>   D1  MIDRANGE: (0.5 + 0.1) / 2 = 0.3;  D2: 0.29999999999999998889
      *>   G1  RANGE: 0.5 - 0.1 = 0.4;  G2: 0.40000000000000002220
      *>   P  MAX (F M2) + N = 0.7999999999999999 (0.79999999999999993338); Q  MAX (F M2) - N = -0.6 (-0.59999999999999997779)
      *>   T  MAX (F M2) * N = 0.06999999999999999 (0.06999999999999999278)
      *>   V  MAX (F M2) / N = 0.14285714285714288 (0.14285714285714287696)
      *>   W  MAX (F M2) ** 3 = 0.0010000000000000002 (0.00100000000000000023)
      *>   X  (MAX (F M2) + N) / N = 1.1428571428571428 (1.14285714285714279370)
      *>   Z1 M ** MAX (F M2) = 0.5 ** 0.1 = 0.9330329915368074 (0.93303299153680741007), the power of a non-integer exponent
      *>   Z2 MAX (F M2) ** M = 0.1 ** 0.5 = 0.31622776601683794 (0.31622776601683794117), the same in the base position
      *>   Y  MAX (M F) + N selects M (both fixed-point): the exact 1.20000000000000000000
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4923ARI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-LONG VALUE 0.1.
       01 M PIC 9V9(20) VALUE 0.5.
       01 M2 PIC 9V9(20) VALUE 0.05.
       01 N PIC 9V9(20) VALUE 0.7.
       01 R PIC S9V9(20).
       PROCEDURE DIVISION.
           DISPLAY "S1 " FUNCTION SUM (FUNCTION MAX (F M2) M)
           COMPUTE R = FUNCTION SUM (FUNCTION MAX (F M2) M)
           DISPLAY "S2 " R
           DISPLAY "E1 " FUNCTION MEAN (FUNCTION MAX (F M2) M)
           COMPUTE R = FUNCTION MEAN (FUNCTION MAX (F M2) M)
           DISPLAY "E2 " R
           DISPLAY "D1 " FUNCTION MIDRANGE (FUNCTION MAX (F M2) M)
           COMPUTE R = FUNCTION MIDRANGE (FUNCTION MAX (F M2) M)
           DISPLAY "D2 " R
           DISPLAY "G1 " FUNCTION RANGE (FUNCTION MAX (F M2) M)
           COMPUTE R = FUNCTION RANGE (FUNCTION MAX (F M2) M)
           DISPLAY "G2 " R
           COMPUTE R = FUNCTION MAX (F M2) + N
           DISPLAY "P " R
           COMPUTE R = FUNCTION MAX (F M2) - N
           DISPLAY "Q " R
           COMPUTE R = FUNCTION MAX (F M2) * N
           DISPLAY "T " R
           COMPUTE R = FUNCTION MAX (F M2) / N
           DISPLAY "V " R
           COMPUTE R = FUNCTION MAX (F M2) ** 3
           DISPLAY "W " R
           COMPUTE R = (FUNCTION MAX (F M2) + N) / N
           DISPLAY "X " R
           COMPUTE R = FUNCTION MAX (M F) + N
           DISPLAY "Y " R
           COMPUTE R = M ** FUNCTION MAX (F M2)
           DISPLAY "Z1 " R
           COMPUTE R = FUNCTION MAX (F M2) ** M
           DISPLAY "Z2 " R
           GOBACK.
       END PROGRAM PB4923ARI.
      *>--- test
      *> id: pb4792_alignment_with_an_unbounded_argument_leaves_the_carrier
      *> rules: [RV-15.88.4-1, RV-15.76.4-1, RV-15.61.4-2, RV-15.61.4-1, RV-15.62.4-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4792 (the function arm of PB4752): under NATIVE arithmetic SUM, RANGE, MEDIAN and MIDRANGE align every argument to the
      *> list's largest scale before they add, and an argument with no digit bound of its own (the value of FUNCTION INTEGER) is bounded
      *> only by its 16-byte carrier, so aligning it beside a fraction leaves the 128-bit lane. The value does not: D = 1000000000000000001
      *> beside F = 1.01 (V9(30)) is a 49-digit integer aligned and a plain 1000000000000000002.01 summed, and the receivers hold it.
      *> The run unit must not end in EC-SIZE-OVERFLOW for a value its receiver holds (15.4.1: "the value returned is an
      *> implementor-defined approximation of the value of that expression", cite.py: OK 15.4.1; the arithmetic expression's value is
      *> the exact one). Expected values are Python Decimal arithmetic, truncated into the receiver (no ROUNDED phrase):
      *>   S1  SUM (FUNCTION INTEGER (D) F) = D + F (15.88.4 1) b), cite.py: OK)           -> 1000000000000000002.010
      *>   S2  RANGE (FUNCTION INTEGER (D) F) = MAX - MIN = D - F (15.76.4 1))             -> 0999999999999999999.990
      *>   S3  MEDIAN (FUNCTION INTEGER (D) F), even: (D + F) / 2 (15.61.4 2))             -> 0500000000000000001.005
      *>   S4  MIDRANGE (FUNCTION INTEGER (D) F) = (MAX + MIN) / 2 (15.62.4 1))            -> 0500000000000000001.005
      *>   S5  MEDIAN (FUNCTION INTEGER (D) F G), odd, G = 0.5: the middle value F          -> 0000000000000000001.010
      *>   S6  control, no argument shifted: SUM (FUNCTION INTEGER (D) FUNCTION INTEGER (E)) -> 1000000000000000002.000
      *> Review round 1 (R1-1): a list whose exact aligned value FITS the carrier is never rounded to the SDIDI's 34 digits. A = 10000 and
      *> H = .9999999999999999999999999999999 (V9(31)): SUM is 10000.9999999999999999999999999999999 (36 digits; its 34-digit image rounds
      *> up to 10001.000...), stored by truncation at five places it is 10000.99999, as FUNCTION INTEGER (A) + H and SUM (A H) give:
      *>   T1  SUM (FUNCTION INTEGER (A) H)       -> 10000.99999
      *>   T2  RANGE (FUNCTION INTEGER (A) H) = A - H = 9999.0000000000000000000000000000001 -> 09999.00000
      *>   T3  MIDRANGE (FUNCTION INTEGER (A) H) = (A + H) / 2 = 5000.49999999...            -> 05000.49999
      *>   T4  MEDIAN (FUNCTION INTEGER (A) H), even, the same mean                         -> 05000.49999
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4792ALN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D  PIC 9(19) VALUE 1000000000000000001.
       01 E  PIC 9(19) VALUE 1.
       01 F  PIC 9V9(30) VALUE 1.010000000000000000000000000000.
       01 G  PIC 9V9 VALUE 0.5.
       01 R1 PIC 9(19)V999.
       01 A  PIC 9(5) VALUE 10000.
       01 H  PIC V9(31) VALUE .9999999999999999999999999999999.
       01 R2 PIC 9(5)V9(5).
       PROCEDURE DIVISION.
           COMPUTE R1 = FUNCTION SUM (FUNCTION INTEGER (D) F)
           DISPLAY "S1 " R1
           COMPUTE R1 = FUNCTION RANGE (FUNCTION INTEGER (D) F)
           DISPLAY "S2 " R1
           COMPUTE R1 = FUNCTION MEDIAN (FUNCTION INTEGER (D) F)
           DISPLAY "S3 " R1
           COMPUTE R1 = FUNCTION MIDRANGE (FUNCTION INTEGER (D) F)
           DISPLAY "S4 " R1
           COMPUTE R1 = FUNCTION MEDIAN (FUNCTION INTEGER (D) F G)
           DISPLAY "S5 " R1
           COMPUTE R1 = FUNCTION SUM (FUNCTION INTEGER (D)
                                      FUNCTION INTEGER (E))
           DISPLAY "S6 " R1
           COMPUTE R2 = FUNCTION SUM (FUNCTION INTEGER (A) H)
           DISPLAY "T1 " R2
           COMPUTE R2 = FUNCTION RANGE (FUNCTION INTEGER (A) H)
           DISPLAY "T2 " R2
           COMPUTE R2 = FUNCTION MIDRANGE (FUNCTION INTEGER (A) H)
           DISPLAY "T3 " R2
           COMPUTE R2 = FUNCTION MEDIAN (FUNCTION INTEGER (A) H)
           DISPLAY "T4 " R2
           GOBACK.
       END PROGRAM PB4792ALN.
      *>--- test
      *> id: pb4826_a_bounded_list_leaving_the_carrier_is_the_exact_value
      *> rules: [RV-15.88.4-1, RV-15.76.4-1, RV-15.61.4-2, RV-15.62.4-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4826 (the bounded arm of PB4792): a native SUM, RANGE, MEDIAN or MIDRANGE whose arguments all have a digit bound but whose
      *> aligned bound leaves the Int128 carrier (a PIC 9(31) item beside a PIC V9(9) one aligns to 40 digits) returns the value of its
      *> equivalent arithmetic expression (ISO 15.88.4 1), 15.76.4 1), 15.61.4 2), 15.62.4 1)), which 15.4.1 leaves to the implementor
      *> as "an implementor-defined approximation of the value of that expression"; the precedence (CLAUDE.md rule 1) sends that latitude
      *> to GnuCOBOL's exact decimal temporary, and the receiver rounds ONCE (14.7.4.3). The value was rounded to the SDIDI's 34
      *> digits first, so a 35-digit value rounded at its last digit, and that rounding carried through the receiver's ROUNDED phrase.
      *> A = 12345678901234567890123456 (26 digits), B = .004999999, C = .005000001. Values by Python Decimal, ROUND_HALF_UP:
      *>   S1  SUM (A B) ROUNDED into 9(26)V99      A + B = ...456.004999999            -> ...456.00   (the 34-digit value .00500000 gave .01)
      *>   S2  A + B ROUNDED, the expression itself the same                            -> ...456.00
      *>   R1  RANGE (A C) ROUNDED into 9(26)V99    A - C = ...455.994999999            -> ...455.99   (the 34-digit value .99500000 gave 456.00)
      *>   D1  MIDRANGE (A B) ROUNDED into 9(25)V999 (A + B) / 2 = ...728.0024999995    -> ...728.002  (the 34-digit value .00250000 gave .003)
      *>   M1  MEDIAN (A B) ROUNDED into 9(25)V999, the mean of the two middle values    -> ...728.002
      *>   M2  DISPLAY MEDIAN (A B), the same mean on the device channel (review R1-2: it was truncated at 34 digits)  -> ...728.0024999995
      *>   D2  DISPLAY MIDRANGE (A B)                                                    -> ...728.0024999995
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4826BND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 12345678901234567890123456.
       01 B PIC V9(9) VALUE 0.004999999.
       01 C PIC V9(9) VALUE 0.005000001.
       01 R PIC 9(26)V99.
       01 H PIC 9(25)V999.
       PROCEDURE DIVISION.
           COMPUTE R ROUNDED = FUNCTION SUM (A B)
           DISPLAY "S1 " R
           COMPUTE R ROUNDED = A + B
           DISPLAY "S2 " R
           COMPUTE R ROUNDED = FUNCTION RANGE (A C)
           DISPLAY "R1 " R
           COMPUTE H ROUNDED = FUNCTION MIDRANGE (A B)
           DISPLAY "D1 " H
           COMPUTE H ROUNDED = FUNCTION MEDIAN (A B)
           DISPLAY "M1 " H
           DISPLAY "M2 " FUNCTION MEDIAN (A B)
           DISPLAY "D2 " FUNCTION MIDRANGE (A B)
           GOBACK.
       END PROGRAM PB4826BND.
      *>--- test
      *> id: pb4860_a_whole_value_argument_keeps_its_value_in_a_list_that_leaves_the_carrier
      *> rules: [RV-15.88.4-1, RV-15.76.4-1, RV-15.62.4-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4860 (the nested arm of PB4826): a native SUM, RANGE or MIDRANGE returns the value of its equivalent arithmetic
      *> expression (ISO 15.88.4 1), 15.76.4 1), 15.62.4 1)), which 15.4.1 leaves to the implementor as "an implementor-defined
      *> approximation of the value of that expression"; the precedence (CLAUDE.md rule 1) sends that latitude to GnuCOBOL's exact
      *> decimal temporary, and the receiver rounds ONCE (14.7.4.3). PB4826 made a list whose aligned bound leaves the Int128 carrier
      *> return that whole value. An ARGUMENT that is itself such a call is a whole value too, but it reached the outer call as an
      *> SDIDI operand, so the outer list took the SDIDI body and rounded the 35-digit value to 34 digits first.
      *> A = 12345678901234567890123456 (26 digits), B = .004999999, Z = 0. Values by Python Decimal, ROUND_HALF_UP:
      *>   S1  SUM (SUM (A B) Z) ROUNDED into 9(26)V99   A + B + Z = ...456.004999999     -> ...456.00  (the 34-digit value gave .01)
      *>   S2  A + B + Z ROUNDED, the expression itself the same                         -> ...456.00
      *>   R1  RANGE (SUM (A B) Z) ROUNDED into 9(26)V99 (A + B) - Z = ...456.004999999   -> ...456.00  (the 34-digit value gave .01)
      *>   D1  MIDRANGE (SUM (A B) Z) ROUNDED into 9(25)V999  (A + B + Z) / 2 = ...728.0024999995 -> ...728.002 (the 34-digit value gave .003)
      *>   D2  DISPLAY SUM (SUM (A B) Z), the same value on the device channel           -> ...456.004999999
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4860NST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 12345678901234567890123456.
       01 B PIC V9(9) VALUE 0.004999999.
       01 Z PIC V9 VALUE 0.
       01 R PIC 9(26)V99.
       01 H PIC 9(25)V999.
       PROCEDURE DIVISION.
           COMPUTE R ROUNDED = FUNCTION SUM (FUNCTION SUM (A B) Z)
           DISPLAY "S1 " R
           COMPUTE R ROUNDED = A + B + Z
           DISPLAY "S2 " R
           COMPUTE R ROUNDED = FUNCTION RANGE (FUNCTION SUM (A B) Z)
           DISPLAY "R1 " R
           COMPUTE H ROUNDED = FUNCTION MIDRANGE (FUNCTION SUM (A B) Z)
           DISPLAY "D1 " H
           DISPLAY "D2 " FUNCTION SUM (FUNCTION SUM (A B) Z)
           GOBACK.
       END PROGRAM PB4860NST.
      *>--- test
      *> id: pb4980_a_function_over_a_nested_selection_is_the_same_for_every_receiver
      *> rules: [RV-15.88.4-1, RV-15.9.4-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4980: ISO 14.9.25.4 GR1 writes MOVE a TO Q1 Q2 as MOVE a TO temp / MOVE temp TO Q1 /
      *> MOVE temp TO Q2, and 15.4.1 adds "the returned value is the same for all instances of a given
      *> function", so a function's value cannot depend on how many receivers the MOVE names. ANNUITY over
      *> a nested MAX, MIN or MEDIAN took the float lane in the two-receiver MOVE (the temporary was a
      *> binary64, 0.3333333333333333 into 9V9(25)) and the SDIDI in the one-receiver MOVE (exact),
      *> because the lane prediction took the selection's exact value for a scale-0 operand where the
      *> renderer hands it on as a run-time-scaled exact value that the function above reads as the SDIDI.
      *> The values are 15.9.4 1) a) 1 / argument-2 for an argument-1 of zero (1/3 = 0.333...) and
      *> 15.9.4 1) b) argument-1 / (1 - (1 + argument-1) ** -argument-2) otherwise: 1.5 / (1 - 2.5 ** -3)
      *> = 1.5 / 0.936 = 1.602564102564102564102564..., each truncated to 25 places by the receiver.
      *> MEDT  ANNUITY (MEDIAN (T (ALL)) 3) over three PIC 9(31) zeros: 15.9.4 1) a) 0.3333333333333333333333333
      *> MEDL  ANNUITY (MEDIAN (U V 1.5E0) 3): the middle of 0 0 1.5 is 0, so 1/3
      *> MAXL  ANNUITY (MAX (U 1.5E0) 3) = 1.6025641025641025641025641
      *> MINL  ANNUITY (MIN (U 1.5E0) 3) = 0.3333333333333333333333333
      *> BAD   the count of cells whose two-receiver value differs from the one-receiver value, which is 0
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4980A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q1 PIC 9V9(25).
       01 Q2 PIC 9V9(25).
       01 Q3 PIC 9V9(25).
       01 TB.
          05 T PIC 9(31) OCCURS 3 VALUE 0.
       01 U PIC 9 VALUE 0.
       01 V PIC 9 VALUE 0.
       01 BAD PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           MOVE FUNCTION ANNUITY (FUNCTION MEDIAN (T (ALL)) 3)
               TO Q1 Q2
           MOVE FUNCTION ANNUITY (FUNCTION MEDIAN (T (ALL)) 3) TO Q3
           DISPLAY "MEDT " Q1 " " Q2 " " Q3
           IF Q1 NOT = Q3 OR Q2 NOT = Q3 ADD 1 TO BAD END-IF
           MOVE FUNCTION ANNUITY (FUNCTION MEDIAN (U V 1.5E0) 3)
               TO Q1 Q2
           MOVE FUNCTION ANNUITY (FUNCTION MEDIAN (U V 1.5E0) 3) TO Q3
           DISPLAY "MEDL " Q1 " " Q2 " " Q3
           IF Q1 NOT = Q3 OR Q2 NOT = Q3 ADD 1 TO BAD END-IF
           MOVE FUNCTION ANNUITY (FUNCTION MAX (U 1.5E0) 3)
               TO Q1 Q2
           MOVE FUNCTION ANNUITY (FUNCTION MAX (U 1.5E0) 3) TO Q3
           DISPLAY "MAXL " Q1 " " Q2 " " Q3
           IF Q1 NOT = Q3 OR Q2 NOT = Q3 ADD 1 TO BAD END-IF
           MOVE FUNCTION ANNUITY (FUNCTION MIN (U 1.5E0) 3)
               TO Q1 Q2
           MOVE FUNCTION ANNUITY (FUNCTION MIN (U 1.5E0) 3) TO Q3
           DISPLAY "MINL " Q1 " " Q2 " " Q3
           IF Q1 NOT = Q3 OR Q2 NOT = Q3 ADD 1 TO BAD END-IF
           DISPLAY "BAD " BAD
           GOBACK.
       END PROGRAM PB4980A.
