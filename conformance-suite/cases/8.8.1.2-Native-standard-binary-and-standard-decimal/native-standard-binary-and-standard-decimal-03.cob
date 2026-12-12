      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb3538_unbounded_operand_quotients
      *> rules: [GR-8.8.1.2-3, GR-14.7.4.3-2]
      *> accept: [2002, 2014, 2023]
      *>---
      *> kb/Work PB3538 branch review finding R1-1: a nested quotient
      *> whose dividend is a function value has no digit bound of its
      *> own, so the compiler forms it past the Int128 lane; the LANE
      *> must not change the VALUE. 8.8.1.2 3) evaluates left to right,
      *> a nested quotient is truncated at the documented native
      *> precision (CONFORMANCE.md DOC-A.1-123: the receiver's or the
      *> operands' fraction digits, whichever is more, plus 14), and
      *> 14.7.4.3 2) truncates into the receiver. So each FUNCTION
      *> spelling equals the data-item spelling beside it:
      *>   ITEMQ / INTQ  2 / 3 = 0.666666666666666666 (scale 18) * 3
      *>                 = 1.999999999999999998, stored 1.9999;
      *>   MODQ   MOD (8 7) = 1: 1 / 3 * 3 stored 0.9999;
      *>   ITEMQ0 / INTQ0 the same into PIC 9(4) (scale 14): 1;
      *>   PRODQ  INTEGER (2) * 8 = 16: 16 / 3 * 3 stored 15.9999;
      *>   DEEPQ  8 / 2 / 2 / 2 / 2 * 2 = 1;
      *>   ITEMREL / INTREL  2 / 3 * 3 = 1.99999999999999 < 2;
      *>   SUMITEM / SUMINT / SUMMIX  10 ** 17 less 10 ** 17 / 3 * 3
      *>          (scale 32) is 10 ** -32, stored 0 in V9(18).
      *> Why each leg can fail: the SDIDI's round-to-odd quotient made
      *> INTQ 2.0000, INTQ0 2, PRODQ 16.0000 and INTREL NOT LESS,
      *> while the item legs kept the truncation; a scale-32 quotient
      *> of BIG (50 digits) passed the Int128 lane on any spelling, and
      *> a sum of a wide value and a function value took the SDIDI too,
      *> so each SUM leg kept a round-to-odd tail (0.00000000000000001).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3538UNQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    PIC 9 VALUE 8.
       01 B    PIC 9 VALUE 2.
       01 T    PIC 9 VALUE 3.
       01 R    PIC 9(4)V9(4) VALUE 0.
       01 RI   PIC 9(4) VALUE 0.
       01 BIG  PIC 9(18) VALUE 100000000000000000.
       01 RX   PIC 9V9(18) VALUE 0.
       01 EX   PIC 9.9(18).
       01 E8   PIC Z(3)9.9(4).
       01 E4   PIC Z(3)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = B / T * T.
           MOVE R TO E8.
           DISPLAY "ITEMQ " E8.
           COMPUTE R = FUNCTION INTEGER (B) / T * T.
           MOVE R TO E8.
           DISPLAY "INTQ " E8.
           COMPUTE R = FUNCTION MOD (A 7) / T * T.
           MOVE R TO E8.
           DISPLAY "MODQ " E8.
           COMPUTE RI = B / T * T.
           MOVE RI TO E4.
           DISPLAY "ITEMQ0 " E4.
           COMPUTE RI = FUNCTION INTEGER (B) / T * T.
           MOVE RI TO E4.
           DISPLAY "INTQ0 " E4.
           COMPUTE R = FUNCTION INTEGER (B) * A / T * T.
           MOVE R TO E8.
           DISPLAY "PRODQ " E8.
           COMPUTE R = FUNCTION INTEGER (A) / B / B / B / B * B.
           MOVE R TO E8.
           DISPLAY "DEEPQ " E8.
           IF B / T * T < 2
              DISPLAY "ITEMREL LESS"
           ELSE
              DISPLAY "ITEMREL NOT LESS"
           END-IF.
           IF FUNCTION INTEGER (B) / T * T < 2
              DISPLAY "INTREL LESS"
           ELSE
              DISPLAY "INTREL NOT LESS"
           END-IF.
           COMPUTE RX = BIG - BIG / T * T.
           MOVE RX TO EX.
           DISPLAY "SUMITEM " EX.
           COMPUTE RX = FUNCTION INTEGER (BIG)
               - FUNCTION INTEGER (BIG) / T * T.
           MOVE RX TO EX.
           DISPLAY "SUMINT " EX.
           COMPUTE RX = FUNCTION INTEGER (BIG) - BIG / T * T.
           MOVE RX TO EX.
           DISPLAY "SUMMIX " EX.
           GOBACK.
       END PROGRAM PB3538UNQ.
      *>--- test
      *> id: pb3538_runtime_precision_quotients
      *> rules: [GR-8.8.1.2-3, GR-14.7.4.3-2, GR-14.7.5-2]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB3538 branch review finding R3-1: a nested quotient
      *> is truncated at the documented native precision (CONFORMANCE.md
      *> DOC-A.1-123: the receiver's or the operands' fraction digits,
      *> whichever is more, plus 14). A NUMVAL value or a power has the
      *> precision it is held at, which only the run time knows (a
      *> NUMVAL value its argument's written places, finding R4-1); it
      *> was given 0, so a quotient of 10**-15 was truncated at 14
      *> places, to zero. 8.8.4.2.4 compares the algebraic values "by the
      *> rules of native arithmetic"; 8.8.1.2 3) evaluates left to
      *> right; 14.7.4.3 2) truncates into R (6 fraction digits).
      *>   NUMVAL 1E-15 has 15 fraction digits, w = 29: 5E-16 > 0;
      *>   POW    10 ** -15 is the same value: GREATER;
      *>   DEEP   / 2 / 2 / 2 keeps w = 29 at every depth: 1.25E-16;
      *>   MUL    1E-15 * 2 carries 15 + 0 digits, / 4 = 5E-16 > 0;
      *>   TINY   NUMVAL 1E-15 / 3 / 3 equals L (PIC V9(15)) / 3 / 3,
      *>          both truncated at w = 29;
      *>   DEPTH  NUMVAL 2 / 3 / 3 equals X / 3 / 3: the quotient
      *>          carries its operands' 0 digits, never its 14 guard
      *>          digits, so w = 14 at both depths;
      *>   NV     2 / 3 = 0.66666666666666666666 (w = 20), / 3 =
      *>          0.22222222222222222222, * 9 = 1.99999999999999999998,
      *>          stored 1.999999, as X / T / T * 9 (IT);
      *>   NEG    the same quotient negated: -1.999999;
      *>   SUM    (0.66666666666666666666 + 1) / 3 =
      *>          0.55555555555555555555, * 9 = 4.99999999999999999995,
      *>          stored 4.999999;
      *>   MULTI  each of two receivers 1.999999;
      *>   ZERO   a zero divisor is the size error condition (14.7.5
      *>          case 2): ON SIZE ERROR runs and R keeps 7.000000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3538RPQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X    PIC 9 VALUE 2.
       01 T    PIC 9 VALUE 3.
       01 Z    PIC 9 VALUE 0.
       01 L    PIC V9(15) VALUE 0.000000000000001.
       01 R    PIC S9(9)V9(6) VALUE 0.
       01 R2   PIC S9(9)V9(6) VALUE 0.
       01 E    PIC -(9)9.9(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION NUMVAL ("0.000000000000001") / 2 > 0
              DISPLAY "NUMVAL GREATER"
           ELSE
              DISPLAY "NUMVAL NOT GREATER"
           END-IF.
           IF 10 ** -15 / 2 > 0
              DISPLAY "POW GREATER"
           ELSE
              DISPLAY "POW NOT GREATER"
           END-IF.
           IF FUNCTION NUMVAL ("0.000000000000001") / 2 / 2 / 2 > 0
              DISPLAY "DEEP GREATER"
           ELSE
              DISPLAY "DEEP NOT GREATER"
           END-IF.
           IF FUNCTION NUMVAL ("0.000000000000001") * 2 / 4 > 0
              DISPLAY "MUL GREATER"
           ELSE
              DISPLAY "MUL NOT GREATER"
           END-IF.
           IF FUNCTION NUMVAL ("0.000000000000001") / T / T
              = L / T / T
              DISPLAY "TINY EQUAL"
           ELSE
              DISPLAY "TINY NOT EQUAL"
           END-IF.
           IF FUNCTION NUMVAL ("2") / T / T = X / T / T
              DISPLAY "DEPTH EQUAL"
           ELSE
              DISPLAY "DEPTH NOT EQUAL"
           END-IF.
           COMPUTE R = FUNCTION NUMVAL ("2") / T / T * 9.
           MOVE R TO E.
           DISPLAY "NV " E.
           COMPUTE R = X / T / T * 9.
           MOVE R TO E.
           DISPLAY "IT " E.
           COMPUTE R = - (FUNCTION NUMVAL ("2") / T) / T * 9.
           MOVE R TO E.
           DISPLAY "NEG " E.
           COMPUTE R = (FUNCTION NUMVAL ("2") / T + 1) / T * 9.
           MOVE R TO E.
           DISPLAY "SUM " E.
           COMPUTE R R2 = FUNCTION NUMVAL ("2") / T / T * 9.
           MOVE R TO E.
           DISPLAY "MULTI " E.
           MOVE R2 TO E.
           DISPLAY "MULTI " E.
           MOVE 7 TO R.
           COMPUTE R = FUNCTION NUMVAL ("2") / Z * T
              ON SIZE ERROR DISPLAY "ZERO SIZE ERROR"
              NOT ON SIZE ERROR DISPLAY "ZERO NO SIZE ERROR"
           END-COMPUTE.
           MOVE R TO E.
           DISPLAY "ZERO " E.
           EXIT PROGRAM.
       END PROGRAM PB3538RPQ.
      *>--- test
      *> id: pb3538_sdidi_lane_quotients
      *> rules: [GR-8.8.1.2-3, GR-14.7.4.3-2, GR-14.7.5-2]
      *> accept: [2002, 2014, 2023]
      *>---
      *> kb/Work PB3538 branch review finding R2-1: a product the
      *> compiler cannot bound within the exact wide form (two
      *> function values, 39 + 39 digits; a function value times a
      *> 20-digit item, whose quotient then needs 79) is formed on the
      *> standard-decimal intermediate, and so is any operation beside
      *> a floating-point literal, a NUMVAL value or a power. The LANE
      *> must not change the VALUE.
      *> 8.8.1.2 3) evaluates left to right, a nested quotient is
      *> truncated at the documented native precision (CONFORMANCE.md
      *> DOC-A.1-123: the receiver's or the operands' fraction digits,
      *> whichever is more, plus 14), and 14.7.4.3 2) truncates into
      *> the receiver. R has 6 fraction digits, so w = 20:
      *>   2 / 7 = 0.28571428571428571428, * 7 = 1.99999999999999999996,
      *>   stored 1.999999 in every spelling (ITEM, INT, WIDE, MOD,
      *>   FLT, NUMVAL, POW) and -1.999999 for -2 (NEG);
      *>   THIRD  1 / 3 / 3 * 9 = 0.99999999999999999999, stored 0.999999;
      *>   DEEP   2 * 512 / 2 nine times = 2, stored 2.000000;
      *>   REL    no receiver, w = 14: 1.99999999999996 < 2, LESS;
      *>   PREC   F8 has 8 fraction digits, so w = 22 on both sides of
      *>          the relation, and both are 1.9999999999999999999998;
      *>   ZERO   a zero divisor is the size error condition (14.7.5
      *>          case 2): ON SIZE ERROR runs and R keeps 9.000000.
      *> Why each leg can fail: the standard-decimal quotient of the
      *> exact value (34 digits, rounded or round-to-odd) made every
      *> product above it round back up to 2.000000, so INT, WIDE, MOD,
      *> FLT, NUMVAL and POW stored 2.000000, REL was NOT LESS, and a
      *> lane that
      *> dropped the operands' fraction digits made PREC NOT EQUAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3538SDQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X    PIC 9 VALUE 2.
       01 Y    PIC 9 VALUE 1.
       01 Z    PIC 9 VALUE 0.
       01 T    PIC 9 VALUE 7.
       01 NX   PIC S9 VALUE -2.
       01 F8   PIC 9V9(8) VALUE 2.
       01 Y20  PIC 9(20) VALUE 1.
       01 R    PIC S9(9)V9(6) VALUE 0.
       01 E    PIC -(9)9.9(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = X * Y / T * T.
           MOVE R TO E.
           DISPLAY "ITEM " E.
           COMPUTE R = FUNCTION INTEGER (X) * FUNCTION INTEGER (Y)
               / T * T.
           MOVE R TO E.
           DISPLAY "INT " E.
           COMPUTE R = FUNCTION INTEGER (X) * Y20 / T * T.
           MOVE R TO E.
           DISPLAY "WIDE " E.
           COMPUTE R = FUNCTION INTEGER (X) * FUNCTION MOD (3 2)
               / T * T.
           MOVE R TO E.
           DISPLAY "MOD " E.
           COMPUTE R = 2.0E0 / T * T.
           MOVE R TO E.
           DISPLAY "FLT " E.
           COMPUTE R = FUNCTION NUMVAL ("2") / T * T.
           MOVE R TO E.
           DISPLAY "NUMVAL " E.
           COMPUTE R = X ** 1 / T * T.
           MOVE R TO E.
           DISPLAY "POW " E.
           COMPUTE R = FUNCTION INTEGER (NX) * FUNCTION INTEGER (Y)
               / T * T.
           MOVE R TO E.
           DISPLAY "NEG " E.
           COMPUTE R = FUNCTION INTEGER (Y) * FUNCTION INTEGER (Y)
               / 3 / 3 * 9.
           MOVE R TO E.
           DISPLAY "THIRD " E.
           COMPUTE R = FUNCTION INTEGER (X) * FUNCTION INTEGER (Y)
               * 512 / 2 / 2 / 2 / 2 / 2 / 2 / 2 / 2 / 2.
           MOVE R TO E.
           DISPLAY "DEEP " E.
           IF FUNCTION INTEGER (X) * FUNCTION INTEGER (Y) / T * T < 2
              DISPLAY "REL LESS"
           ELSE
              DISPLAY "REL NOT LESS"
           END-IF.
           IF F8 * FUNCTION INTEGER (Y) * FUNCTION INTEGER (Y) / T * T
              = F8 * Y * Y / T * T
              DISPLAY "PREC EQUAL"
           ELSE
              DISPLAY "PREC NOT EQUAL"
           END-IF.
           MOVE 9 TO R.
           COMPUTE R = FUNCTION INTEGER (X) * FUNCTION INTEGER (Y)
               / Z * T
              ON SIZE ERROR DISPLAY "ZERO SIZE ERROR"
              NOT ON SIZE ERROR DISPLAY "ZERO NO SIZE ERROR"
           END-COMPUTE.
           MOVE R TO E.
           DISPLAY "ZERO " E.
           GOBACK.
       END PROGRAM PB3538SDQ.
      *>--- test
      *> id: pb3538_chained_division_native
      *> rules: [GR-8.8.1.2-3, GR-14.7.4.3-2, GR-14.7.5-5]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB3538 - the DEPTH of an arithmetic expression never
      *> changes its value, and a size error is raised only for a VALUE
      *> outside the intermediate's range, under native arithmetic.
      *> 8.8.1.2 3): "When the sequence of execution is not specified by
      *> parentheses, the order of execution of consecutive operations of
      *> the same hierarchical level is from left to right", so
      *> 8 / 2 / 2 / 2 = 1 and 8 / 2 / 2 / 2 / 2 = 0.5.
      *> 14.7.4.3 2): "If the ROUNDED phrase is not specified, execution
      *> is as if ROUNDED MODE IS TRUNCATION had been specified", so 0.5
      *> stores 0 in PIC 9(4), and 8 halved ten times (0.0078125) 0.0078.
      *> 14.7.5 5): a size error arises "when an arithmetic operation on
      *> the intermediate data item would cause the new value to be
      *> outside of the allowed range" - and no value here is near the
      *> documented range (CONFORMANCE.md DOC-A.1-123 / DOC-A.1-179).
      *> Why each leg can fail: the nested quotient's working scale used
      *> to grow by 14 guard digits per division (14, 28, 42), so the
      *> fourth division left the 128-bit carrier: FOUR-CHECKED took ON
      *> SIZE ERROR with R unchanged, FOUR ended the run unit with
      *> EC-SIZE-OVERFLOW, P3 (three quotients multiplied, scale 42) did
      *> the same, and the relation and the depth-10 chains could not be
      *> evaluated at all. T10 (1 / 3 ten times, 1 / 59049 =
      *> 0.0000169350878...) checks that the bounded intermediate still
      *> carries the digits a 12-place receiver keeps, truncated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3538NAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    PIC 9 VALUE 8.
       01 B    PIC 9 VALUE 2.
       01 T    PIC 9 VALUE 3.
       01 ONE  PIC 9 VALUE 1.
       01 R    PIC 9(4) VALUE 1234.
       01 R4   PIC 9V9(4) VALUE 0.
       01 R12  PIC 9V9(12) VALUE 0.
       01 E4   PIC Z(3)9.
       01 F4   PIC 9.9(4).
       01 F12  PIC 9.9(12).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = A / B / B / B.
           MOVE R TO E4.
           DISPLAY "THREE " E4.
           MOVE 1234 TO R.
           COMPUTE R = A / B / B / B / B
               ON SIZE ERROR DISPLAY "FOUR-CHECKED SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "FOUR-CHECKED NO SIZE ERROR"
           END-COMPUTE.
           MOVE R TO E4.
           DISPLAY "FOUR-CHECKED " E4.
           MOVE 1234 TO R.
           COMPUTE R = A / B / B / B / B.
           MOVE R TO E4.
           DISPLAY "FOUR " E4.
           COMPUTE R = (A / B) * (A / B) * (A / B).
           MOVE R TO E4.
           DISPLAY "P3 " E4.
           IF A / B / B / B / B > 0
               DISPLAY "REL GREATER"
           ELSE
               DISPLAY "REL NOT GREATER"
           END-IF.
           COMPUTE R4 = A / B / B / B / B / B / B / B / B / B / B.
           MOVE R4 TO F4.
           DISPLAY "D10 " F4.
           COMPUTE R4 = ONE / T / T / T / T / T / T / T / T / T / T.
           MOVE R4 TO F4.
           DISPLAY "T10-4 " F4.
           COMPUTE R12 = ONE / T / T / T / T / T / T / T / T / T / T.
           MOVE R12 TO F12.
           DISPLAY "T10-12 " F12.
           EXIT PROGRAM.
       END PROGRAM PB3538NAT.
      *>--- test
      *> id: pb3538_unbounded_operand_products
      *> rules: [GR-8.8.1.2-3, GR-14.7.4.3-2, GR-14.7.5-5]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB3538's sibling arms under native arithmetic: a value
      *> only bounded by its carrier (a function result) or by the
      *> magnitude of its operands' PICTUREs, as an operand of a product,
      *> a quotient, a subscript and a DIVIDE REMAINDER back-multiply.
      *> 8.8.1.2 3) evaluates left to right and 14.7.4.3 2) truncates
      *> into the receiver; 14.7.5 5) licenses a size error only for a
      *> VALUE outside the intermediate's range (CONFORMANCE.md
      *> DOC-A.1-123 / DOC-A.1-179), and no value here is near it:
      *>   MEAN3  MEAN(1.5 2) = 1.75, cubed 5.359375, stored 5.3593;
      *>   SUB    TE (8 / 2 / 2 / 2 / 2 * 6 + 1) = TE (4) = 4;
      *>   BIGQ   999999999999999999 / 0.000000000000000003 / 10 ** 18
      *>          = 333333333333333333;
      *>   DREM   8 / 3 = 2 remainder 2 (14.9.12.4 GR6, GR7) with a
      *>          binary quotient receiver whose digits are its container's.
      *> Why each leg can fail: a product of three scale-18 function
      *> values used to be multiplied at scale 54 and end the run unit
      *> with EC-SIZE-OVERFLOW; the subscript's nested quotients
      *> compounded their scale like any other (kb/Work PB3538); a
      *> quotient by a tiny divisor must not lose the digits its
      *> receiver keeps; and the remainder's back-multiply must stay exact.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3538UNB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    PIC 9 VALUE 8.
       01 B    PIC 9 VALUE 2.
       01 T    PIC 9 VALUE 3.
       01 F    PIC 9V9(18) VALUE 1.5.
       01 G    PIC 9V9(18) VALUE 2.
       01 BIG  PIC 9(18) VALUE 999999999999999999.
       01 TINY PIC V9(18) VALUE 0.000000000000000003.
       01 Q5   PIC S9(4) COMP-5 VALUE 0.
       01 R    PIC 9(4)V9(4) VALUE 0.
       01 W    PIC 9(18)V9(4) VALUE 0.
       01 RM   PIC 9(4)V9(4) VALUE 0.
       01 TB.
          05 TE PIC 9 OCCURS 5.
       01 E8   PIC Z(3)9.9(4).
       01 EW   PIC Z(17)9.9(4).
       01 EQ   PIC -(4)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO TE (1). MOVE 2 TO TE (2). MOVE 3 TO TE (3).
           MOVE 4 TO TE (4). MOVE 5 TO TE (5).
           COMPUTE R = FUNCTION MEAN (F G) * FUNCTION MEAN (F G)
               * FUNCTION MEAN (F G).
           MOVE R TO E8.
           DISPLAY "MEAN3 " E8.
           MOVE TE (A / B / B / B / B * 6 + 1) TO R.
           MOVE R TO E8.
           DISPLAY "SUB " E8.
           COMPUTE W = BIG / TINY / 1000000000000000000 + 0.
           MOVE W TO EW.
           DISPLAY "BIGQ " EW.
           DIVIDE A BY T GIVING Q5 REMAINDER RM.
           MOVE Q5 TO EQ.
           MOVE RM TO E8.
           DISPLAY "DREM " EQ " " E8.
           GOBACK.
       END PROGRAM PB3538UNB.
      *>--- test
      *> id: pb3538_chained_division_standard_decimal
      *> rules: [GR-8.8.1.2-3, GR-14.7.4.3-2, GR-8.8.1.5.2-1]
      *> accept: [2014, 2023]
      *>---
      *> kb/Work PB3538's chains under ARITHMETIC IS STANDARD-DECIMAL,
      *> where 8.8.1.5.2 fixes the intermediate: every operation is an
      *> SDIDI value of 34 significant digits, whatever the expression's
      *> depth. 8.8.1.2 3) evaluates left to right, so 8 / 2 / 2 / 2 / 2
      *> is 0.5, three quotients 4 * 4 * 4 = 64, and 8 halved ten times
      *> is 0.0078125; 14.7.4.3 2) truncates each into its receiver.
      *> 1 / 3 ten times is 1 / 59049 rounded at each step to 34 digits
      *> (11.9.11.2 3) a) and b), NEAREST-AWAY-FROM-ZERO): its first 12
      *> places, 0.000016935087, are those of the exact value.
      *> Why each leg can fail: the native lane's compounding scale
      *> (PB3538) must not exist here either - a size error, an abort or
      *> a lost digit in any leg is the defect.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3538SDD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    PIC 9 VALUE 8.
       01 B    PIC 9 VALUE 2.
       01 T    PIC 9 VALUE 3.
       01 ONE  PIC 9 VALUE 1.
       01 R    PIC 9(4) VALUE 1234.
       01 R4   PIC 9V9(4) VALUE 0.
       01 R12  PIC 9V9(12) VALUE 0.
       01 E4   PIC Z(3)9.
       01 F4   PIC 9.9(4).
       01 F12  PIC 9.9(12).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = A / B / B / B / B
               ON SIZE ERROR DISPLAY "FOUR-CHECKED SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "FOUR-CHECKED NO SIZE ERROR"
           END-COMPUTE.
           MOVE R TO E4.
           DISPLAY "FOUR-CHECKED " E4.
           COMPUTE R = (A / B) * (A / B) * (A / B).
           MOVE R TO E4.
           DISPLAY "P3 " E4.
           COMPUTE R4 = A / B / B / B / B / B / B / B / B / B / B.
           MOVE R4 TO F4.
           DISPLAY "D10 " F4.
           COMPUTE R4 = ONE / T / T / T / T / T / T / T / T / T / T.
           MOVE R4 TO F4.
           DISPLAY "T10-4 " F4.
           COMPUTE R12 = ONE / T / T / T / T / T / T / T / T / T / T.
           MOVE R12 TO F12.
           DISPLAY "T10-12 " F12.
           GOBACK.
       END PROGRAM PB3538SDD.
      *>--- test
      *> id: pb3538_written_precision
      *> rules: [GR-8.8.1.2-3, GR-8.3.3.3.3-5]
      *> accept: [2002, 2014, 2023]
      *>---
      *> kb/Work PB3538 branch review finding R4-1: a nested quotient
      *> is truncated at the documented native precision (CONFORMANCE.md
      *> DOC-A.1-123: the receiver's or the operands' fraction digits,
      *> whichever is more, plus 14), and an operand's fraction digits
      *> are the places it is WRITTEN or DECLARED at, whatever the
      *> notation: 2.50, a PIC 9V99 item holding 2.50, 2.50E0 (by
      *> 8.3.3.3.3 rule 5, the significand 2.50 times 10 ** 0) and
      *> NUMVAL ("2.50") all have 2. Counting the value's significant digits dropped the
      *> trailing zero, so the float literal and the NUMVAL value had 1
      *> and their quotient was truncated one place sooner. 8.8.4.2.4
      *> compares the algebraic values "by the rules of native
      *> arithmetic"; 8.8.1.2 3) evaluates left to right.
      *>   FIX ITEM FLT NUMV NUMX   w = 2 + 14 = 16 (no receiver):
      *>          2.50 / 3 = 0.8333333333333333, times 10 ** 15 is
      *>          833333333333333.3 > 833333333333333: GREATER, for the
      *>          literal, the item, the float literal, NUMVAL of a
      *>          literal and NUMVAL of an item holding "2.50";
      *>   FLTEQ NUMVEQ   each equals the 2.50 spelling: EQUAL;
      *>   SHORT  2.5E0 is written at 1 place, as 2.5 is: w = 15,
      *>          0.833333333333333 times 10 ** 15 is 833333333333333:
      *>          NOT GREATER, and equal to the 2.5 spelling (SHORTEQ).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3538WP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I250 PIC 9V99 VALUE 2.50.
       01 T250 PIC X(4) VALUE "2.50".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF 2.50 / 3 * 1000000000000000 > 833333333333333
              DISPLAY "FIX GREATER"
           ELSE
              DISPLAY "FIX NOT GREATER"
           END-IF.
           IF I250 / 3 * 1000000000000000 > 833333333333333
              DISPLAY "ITEM GREATER"
           ELSE
              DISPLAY "ITEM NOT GREATER"
           END-IF.
           IF 2.50E0 / 3 * 1000000000000000 > 833333333333333
              DISPLAY "FLT GREATER"
           ELSE
              DISPLAY "FLT NOT GREATER"
           END-IF.
           IF FUNCTION NUMVAL ("2.50") / 3 * 1000000000000000
                 > 833333333333333
              DISPLAY "NUMV GREATER"
           ELSE
              DISPLAY "NUMV NOT GREATER"
           END-IF.
           IF FUNCTION NUMVAL (T250) / 3 * 1000000000000000
                 > 833333333333333
              DISPLAY "NUMX GREATER"
           ELSE
              DISPLAY "NUMX NOT GREATER"
           END-IF.
           IF 2.50E0 / 3 * 1000000000000000
                 = 2.50 / 3 * 1000000000000000
              DISPLAY "FLTEQ EQUAL"
           ELSE
              DISPLAY "FLTEQ NOT EQUAL"
           END-IF.
           IF FUNCTION NUMVAL ("2.50") / 3 * 1000000000000000
                 = 2.50 / 3 * 1000000000000000
              DISPLAY "NUMVEQ EQUAL"
           ELSE
              DISPLAY "NUMVEQ NOT EQUAL"
           END-IF.
           IF 2.5E0 / 3 * 1000000000000000 > 833333333333333
              DISPLAY "SHORT GREATER"
           ELSE
              DISPLAY "SHORT NOT GREATER"
           END-IF.
           IF 2.5E0 / 3 * 1000000000000000
                 = 2.5 / 3 * 1000000000000000
              DISPLAY "SHORTEQ EQUAL"
           ELSE
              DISPLAY "SHORTEQ NOT EQUAL"
           END-IF.
           GOBACK.
       END PROGRAM PB3538WP.
      *>--- test
      *> id: pb158-stacked-unary-identifier
      *> rules: [GR-8.8.1.2-4]
      *> portable: unverified
      *>---
      *> ISO 8.8.1.2 Table 3, row "Unary + or -" x column "Unary + or
      *> -" = '-' (an invalid pair). REJECTS AT EVERY EDITION: Table 3
      *> is a formation rule with no introducedIn, so this is not an
      *> edition gate and --permissive has no arm for it (that mode
      *> softens REMOVED constructs only). The operand is an
      *> IDENTIFIER, so the 8.3.3.3.2 rule 2 signed-literal reading is
      *> unavailable no matter how the sign is spaced. kb/Work PB158.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB158N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(4) VALUE 5.
       01 R PIC S9(6) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = - - A.
           STOP RUN.
      *>--- test
      *> id: pb158-stacked-unary-literal
      *> rules: [GR-8.8.1.2-4]
      *> portable: unverified
      *>---
      *> THE SECOND SIGN SOURCE, AND THE ONE A GRAMMAR-ONLY FIX WOULD
      *> LEAVE OPEN. 'signedNumericLiteral : (PLUS|MINUS)? ...' MEANS
      *> A SIGN CAN REACH AN OPERAND WITHOUT GOING THROUGH
      *> unaryExpression's addOp, so tightening that rule alone would
      *> still admit this. IT IS A TABLE 3 VIOLATION BECAUSE THE
      *> SECOND SIGN IS SEPARATED FROM THE DIGITS: 8.3.3.3.2 rule 2
      *> makes a numeric literal "a character-string" whose sign is
      *> "the leftmost character of the literal", and a space is a
      *> separator (8.3.5) - so '- 2' is a unary operator applied to
      *> 2, not the literal -2. THE ADJACENT SPELLING '- -2' IS
      *> PERMISSIBLE and is pinned in the positive golden
      *> pb158_arith_precedence_spine (R12). kb/Work PB158.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB158N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(6) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = - - 2.
           STOP RUN.
      *>--- test
      *> id: pb4569_native_integer_power_exact_85
      *> rules: [GR-8.8.1.2-6]
      *>---
      *> kb/Work PB4569: the exact integer power of
      *> pb4569_native_integer_power_exact is witnessed against items of
      *> 19 to 31 digits (B65 = 2**65 has 20), which COBOL-2002
      *> introduced (construct pic-wide-19-digits-2002, ISO 8.3.3.3.2),
      *> and by intrinsic functions, so under --std 85 the program is
      *> refused at the item and the lane is never reached there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4569POWEXACT85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B65   PIC 9(20) VALUE 36893488147419103232.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF 2 ** 130 = B65 * B65
               DISPLAY "TRUE"
           ELSE
               DISPLAY "FALSE".
           STOP RUN.
      *>--- test
      *> id: pb4587_native_power_reduced_once_85
      *> rules: [GR-8.8.1.2-6]
      *>---
      *> kb/Work PB4587: the exact power of pb4587_native_power_reduced_once
      *> is witnessed against receivers of 19 to 31 digits (R30 holds 31),
      *> which COBOL-2002 introduced (ISO 8.3.3.3.2), so under --std 85
      *> the program is refused at the item and the lane is never reached.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4587POW85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X101  PIC 9V99 VALUE 1.01.
       01 R30   PIC 9V9(30).
       PROCEDURE DIVISION.
           COMPUTE R30 = X101 ** 119.
           STOP RUN.
       END PROGRAM PB4587POW85.
      *>--- test
      *> id: pb4592_exact_past_the_wide_form_85
      *> rules: [GR-8.8.1.2-6]
      *>---
      *> kb/Work PB4592: the exact intermediate of
      *> pb4592_exact_past_the_wide_form is witnessed with
      *> floating-point numeric literals (1.0E0, 1.0E-50), which
      *> COBOL-2002 introduced (ISO 8.3.3.3.3 1)), so under --std 85 the
      *> program is refused at the literal and the lane is never reached.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4592E85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(18) VALUE 999999999999999999.
       01 R   PIC S9(9).
       PROCEDURE DIVISION.
           COMPUTE R = BIG * BIG * 1.0E0 - BIG * BIG.
           STOP RUN.
       END PROGRAM PB4592E85.
