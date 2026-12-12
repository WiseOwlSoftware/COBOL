      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f32_01
      *> rules: [1989-AR-A.2.2-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.2 AR1 - a numeric argument is an arithmetic
      *> expression whose value, INCLUDING ITS OPERATIONAL SIGN, is used
      *> in determining the function's value. Each argument below is an
      *> arithmetic expression over a data item (not a bare literal).
      *> Line 1: INTEGER (W-A - 2.5) = INTEGER (-1.5) = -2 (greatest
      *> integer not greater than); a dropped sign gives 1.
      *> Line 2: INTEGER (W-A + 2.5) = INTEGER (3.5) = 3.
      *> Line 3: INTEGER-PART (W-A - 2.5) = INTEGER-PART (-1.5) = -1.
      *> Line 4: MEAN (W-A * 3, 0 - W-A) = (3 + -1) / 2 = 1; a dropped
      *> sign gives 2.
      *> Line 5: SQRT (W-B * W-B), W-B = -4: SQRT (16) = 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3201.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A    PIC 9      VALUE 1.
       01 W-B    PIC S9     VALUE -4.
       01 W-R    PIC -9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-R = FUNCTION INTEGER (W-A - 2.5).
           DISPLAY "INTEGER(1-2.5)=" W-R.
           COMPUTE W-R = FUNCTION INTEGER (W-A + 2.5).
           DISPLAY "INTEGER(1+2.5)=" W-R.
           COMPUTE W-R = FUNCTION INTEGER-PART (W-A - 2.5).
           DISPLAY "INTEGER-PART(1-2.5)=" W-R.
           COMPUTE W-R = FUNCTION MEAN (W-A * 3, 0 - W-A).
           DISPLAY "MEAN(3,-1)=" W-R.
           COMPUTE W-R ROUNDED = FUNCTION SQRT (W-B * W-B).
           DISPLAY "SQRT(-4*-4)=" W-R.
           EXIT PROGRAM.
       END PROGRAM G85F3201.
      *>--- test
      *> id: g85_bf04_07
      *> rules: [1989-AR-A.2.2-2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION MAX/ORD-MAX) and fixes none:
      *> without a PROGRAM COLLATING SEQUENCE clause "the program
      *> collating sequence is the native collating sequence"
      *> (§1985:VI.4.4.4 GR6), which the implementor defines, so the
      *> value read (and the order, where the function compares) is the
      *> implementor's and no portable program observes it. FUNCTION
      *> MAX compares "according to the rules for simple conditions"
      *> (§1989:A.2.23.4 RV1). FUNCTION ORD-MAX compares "according to
      *> the rules for simple conditions" (§1989:A.2.32.4 RV2). No
      *> portable program observes the expected lines, so the test
      *> stays out of the portable suite and WiseOwl alone runs it.
      *> §1989:A.2.2 AR2 - alphabetic arguments: an alphabetic item or
      *> an
      *> all-alphabetic nonnumeric literal; its size can be used
      * Every argument here is an alphabetic one AR2 admits: AL1, AL2,
      * AL3 are PIC A items, "ABCDEFG" and "ABC DEF" literals of
      * alphabetic characters only. "The size associated with the
      * argument can be used in determining the value of the function":
      * LENGTH(AL1) = 5, LENGTH("ABCDEFG") = 7; LOWER-CASE keeps the
      * argument's length 11 (A.2.22.4 RV2) and lowers it: [hello world
      * ]; MAX(AL1 AL2) is alphanumeric (A.2.23.1) of the selected
      * argument's size (A.2.23.4 RV3): PEAR > APPLE ("PEAR " against
      * "APPLE"), so [PEAR ...], length 4, and ORD-MAX = 2. A result
      * sized from the wrong argument answers MAXLEN=0005.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0407.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AL1 PIC A(5) VALUE "APPLE".
       01 AL2 PIC A(4) VALUE "PEAR".
       01 AL3 PIC A(11) VALUE "HELLO WORLD".
       01 W-N4 PIC 9(4).
       01 W-X12 PIC X(12).
       01  W-N4-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE W-N4 = FUNCTION LENGTH (AL1).
           MOVE W-N4 TO W-N4-E
           DISPLAY "LENITEM=" W-N4-E.
           COMPUTE W-N4 = FUNCTION LENGTH ("ABCDEFG").
           MOVE W-N4 TO W-N4-E
           DISPLAY "LENLIT=" W-N4-E.
           MOVE FUNCTION LOWER-CASE (AL3) TO W-X12.
           DISPLAY "LOWER=[" W-X12 "]".
           COMPUTE W-N4 = FUNCTION LENGTH (FUNCTION LOWER-CASE (AL3)).
           MOVE W-N4 TO W-N4-E
           DISPLAY "LOWERLEN=" W-N4-E.
           MOVE FUNCTION LOWER-CASE ("ABC DEF") TO W-X12.
           DISPLAY "LOWERLIT=[" W-X12 "]".
           MOVE FUNCTION MAX (AL1 AL2) TO W-X12.
           DISPLAY "MAX=[" W-X12 "]".
           COMPUTE W-N4 = FUNCTION LENGTH (FUNCTION MAX (AL1 AL2)).
           MOVE W-N4 TO W-N4-E
           DISPLAY "MAXLEN=" W-N4-E.
           COMPUTE W-N4 = FUNCTION ORD-MAX (AL1 AL2).
           MOVE W-N4 TO W-N4-E
           DISPLAY "ORDMAX=" W-N4-E.
           EXIT PROGRAM.
       END PROGRAM G85BF0407.
      *>--- test
      *> id: g85_f33_01
      *> rules: [1989-AR-A.2.2-3]
      *> accept: [85]
      *>---
      *> §1989:A.2.2 AR3 - an alphanumeric argument may be a data item of
      *> class alphabetic, a data item of class alphanumeric (an elementary
      *> item and a group item, whose class is alphanumeric) or a nonnumeric
      *> literal, and the size of the argument is used: REVERSE of each.
      *> Line 2 fails if the size of W-ALNUM (5, trailing spaces) is not
      *> used; line 3 fails if the group is not taken as alphanumeric; a
      *> refusal of any argument fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3301.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-ALPHA PIC A(4) VALUE "ABCD".
       01 W-ALNUM PIC X(5) VALUE "XY".
       01 W-GRP.
          05 W-G1 PIC X(2) VALUE "PQ".
          05 W-G2 PIC 9(2) VALUE 12.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "[" FUNCTION REVERSE (W-ALPHA) "]".
           DISPLAY "[" FUNCTION REVERSE (W-ALNUM) "]".
           DISPLAY "[" FUNCTION REVERSE (W-GRP) "]".
           DISPLAY "[" FUNCTION REVERSE ("LIT") "]".
           EXIT PROGRAM.
       END PROGRAM G85F3301.
      *>--- test
      *> id: 1989-AR-A_2_2-4
      *> rules: [1989-AR-A.2.2-4]
      *> accept: [85]
      *>---
      *> §1989:A.2.2 AR4 (GENERAL DESCRIPTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL VALUE "123900".
          05 ROW-E OCCURS 2 TIMES.
             10 ELEM PIC 9 OCCURS 3 TIMES.
       01 W-A PIC S9(2) VALUE -11.
       01 W-B PIC 9 VALUE 2.
       01 W-R PIC 9(3).
       01  W-R-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-R = FUNCTION MOD (W-A, W-B + 3).
           MOVE W-R TO W-R-E
           DISPLAY W-R-E.
           COMPUTE W-R = FUNCTION FACTORIAL (W-B + 1).
           MOVE W-R TO W-R-E
           DISPLAY W-R-E.
           COMPUTE W-R = FUNCTION ORD-MAX (ELEM (ALL, ALL)).
           MOVE W-R TO W-R-E
           DISPLAY W-R-E.
           EXIT PROGRAM.
       END PROGRAM ARGINT.
      *>--- test
      *> id: g85_f13_05
      *> rules: [1989-GR-A.2.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.3 GR1 - an alphanumeric function is of class and
      *> category alphanumeric, its size is the one its definition
      *> states, and its usage is implicitly DISPLAY.
      *>   LEN   size: REVERSE returns exactly the length of argument-1
      *>         (§1989:A.2.38.1), so LENGTH of it is 5.
      *>   [..]  category alphanumeric: an alphanumeric to alphanumeric
      *>         move, left aligned and space filled to 8; and to an
      *>         alphanumeric edited receiver (XXBXXX).
      *>   NUM   category alphanumeric: to a numeric receiver the value
      *>         moves as an unsigned integer (§1985:VI.6.19.4 GR4b.3).
      *>   CLS   class conditions on the function: admitted only for an
      *>         operand whose usage is DISPLAY (§1985:VI.6.3.1.2).
      *> Why each leg can fail: a refusal of the class condition denies
      *> the implicit DISPLAY usage; a wrong length, alignment or value
      *> denies the size or the category.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1305.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W5      PIC X(5) VALUE "ab1cd".
       01  W2      PIC X(2) VALUE "21".
       01  W3      PIC X(3) VALUE "xyz".
       01  N4      PIC 9(4).
       01  R-X8    PIC X(8).
       01  R-ANED  PIC XXBXXX.
       01  R-N4    PIC 9(4).
       01  N4-E PIC ZZZ9.
       01  R-N4-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE N4 = FUNCTION LENGTH (FUNCTION REVERSE (W5)).
           MOVE N4 TO N4-E
           DISPLAY "LEN=" N4-E.
           MOVE FUNCTION UPPER-CASE (W5) TO R-X8.
           DISPLAY "[" R-X8 "]".
           MOVE FUNCTION REVERSE (W5) TO R-ANED.
           DISPLAY "[" R-ANED "]".
           MOVE FUNCTION REVERSE (W2) TO R-N4.
           MOVE R-N4 TO R-N4-E
           DISPLAY "NUM=" R-N4-E.
           IF FUNCTION UPPER-CASE (W3) IS ALPHABETIC
               DISPLAY "CLS1=ALPHABETIC"
           ELSE
               DISPLAY "CLS1=NOT-ALPHABETIC".
           IF FUNCTION REVERSE (W2) IS NUMERIC
               DISPLAY "CLS2=NUMERIC"
           ELSE
               DISPLAY "CLS2=NOT-NUMERIC".
           EXIT PROGRAM.
       END PROGRAM G85F1305.
      *>--- test
      *> id: g85_x03
      *> rules: [1989-GR-A.2.3-2]
      *> portable: unverified
      *>---
      *> §1989:A.2.3 GR2: "A numeric function may not be referenced
      *> where an integer operand is required, even though a particular
      *> reference may yield an integer value." CHAR's argument-1 must be
      *> an integer, and SQRT is a numeric function, so line 8 of the
      *> program below is refused although SQRT (4) is 2. WiseOwl refuses
      *> it at 85 with COBOL1627; a compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE FUNCTION CHAR (FUNCTION SQRT (4)) TO C.
           STOP RUN.
      *>--- test
      *> id: g85_x42
      *> rules: [1989-GR-A.2.3-2]
      *> accept: [85]
      *>---
      *> §1989:A.2.3 GR2 (1989-GR-A.2.3-2). An output test, the
      *> accepted half beside the refusal g85_x03: 'A numeric function
      *> is always considered to have an operational sign.' NUMVAL and
      *> REM are numeric functions (§1989:A.2.29.1, §1989:A.2.37.1),
      *> used here only in arithmetic expressions. Derived: NUMVAL
      *> ("-2.5") is -2.5, so the relation is true and the value keeps
      *> its sign; REM (-7 2) = -7 - (2 * INTEGER-PART (-3.5)) = -7 -
      *> (2 * -3) = -1 (§1989:A.2.37.4 RV1). An unsigned result would
      *> print NOT NEGATIVE, 2.5 and 1.0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X42.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC S9V9.
       01  E PIC -9.9.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           IF FUNCTION NUMVAL ("-2.5") < 0
               DISPLAY "NUMVAL NEGATIVE"
           ELSE
               DISPLAY "NUMVAL NOT NEGATIVE"
           END-IF.
           COMPUTE S = FUNCTION NUMVAL ("-2.5").
           MOVE S TO E.
           DISPLAY "NUMVAL " E.
           COMPUTE S = FUNCTION REM (-7 2).
           MOVE S TO E.
           DISPLAY "REM " E.
           EXIT PROGRAM.
       END PROGRAM G85X42.
      *>--- test
      *> id: g85_x43
      *> rules: [1989-GR-A.2.3-3]
      *> accept: [85]
      *>---
      *> §1989:A.2.3 GR3 (1989-GR-A.2.3-3). An output test, the
      *> accepted half beside the refusal of g85_x02 (which pins
      *> 1985-SR-IV.4.3.8.3.3-4): 'An integer function can be
      *> referenced where an integer operand is required and where a
      *> signed operand is allowed.' MOD requires integer arguments
      *> (§1989:A.2.28.3 AR1); INTEGER is an integer function.
      *> Derived: INTEGER (-2.5) is -3, the greatest
      *> integer not greater than -2.5 (§1989:A.2.15.4 RV1); MOD (-3 2)
      *> = -3 - (2 * INTEGER (-1.5)) = -3 - (2 * -2) = 1
      *> (§1989:A.2.28.4 RV1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X43.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T PIC S99.
       01  F PIC -99.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           COMPUTE T = FUNCTION INTEGER (-2.5).
           MOVE T TO F.
           DISPLAY "INTEGER " F.
           COMPUTE T = FUNCTION MOD (FUNCTION INTEGER (-2.5) 2).
           MOVE T TO F.
           DISPLAY "MOD " F.
           EXIT PROGRAM.
       END PROGRAM G85X43.
