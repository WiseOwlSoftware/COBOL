      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4641_final_transfer_quotient_of_sdidi_operands_85
      *> rules: [DOC-A.1-123, GR-8.8.1.2-1]
      *>---
      *> kb/Work PB4641: the lane of
      *> pb4641_final_transfer_quotient_of_sdidi_operands needs
      *> floating-point literals and items past 18 digits, which
      *> COBOL-2002 introduced. Under --std 85 the program is refused
      *> at the item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4641QUOT85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R    PIC 9.
       01 RT   PIC V9(30).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R ROUNDED
               = 9.999999999999999999999999999999999E-1 / 2.0E0
           COMPUTE RT
               = 9.999999999999999999999999999999999E-1 / 2.0E0
           STOP RUN.
      *>--- test
      *> id: pb4641_float_edited_narrow_receiver_quotient
      *> rules: [DOC-A.1-123, GR-8.8.1.2-1]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> Accepted from 2014 (kb/Work PB5613): a literal here has a significand of more than 31 digits or an exponent of four
      *> digits, which §2002:8.3.1.2.2.2 refuses at 2002 (31 digits, a maximum of three exponent digits).
      *> kb/Work PB4641 review R2-1: a floating-point edited receiver
      *> whose significand holds 29 digits or fewer (PICTURE, §2023:13.18.40.3 SR15;
      *> at 2002 the exponent counts too, §2002:13.16.38.2 SR6)
      *> still takes the final-transfer quotient rounded ONCE. The
      *> exact quotient of 9.99...9E-1 (33 nines) by 2.0E0 is
      *> .49999999999999999999999999999999995 (35 digits, a tie at the
      *> 35th); truncated to 29 digits it is .4999... (29 nines); ROUNDED
      *> it is .5 (the 30th digit is 9). A double rounding through 34
      *> digits would store .5000... in the truncating receiver.
      *> EXPECTED, DERIVED (Python Decimal): see above.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4641FLOATEDNARROW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F1  PIC +.9(29)E+9.
       01 F2  PIC +.9(29)E+9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE F1 = 9.999999999999999999999999999999999E-1 / 2.0E0
           DISPLAY "F1 " F1
           COMPUTE F2 ROUNDED =
               9.999999999999999999999999999999999E-1 / 2.0E0
           DISPLAY "F2 " F2
           GOBACK.
       END PROGRAM PB4641FLOATEDNARROW.
      *>--- test
      *> id: pb4641_float_edited_receiver_quotient
      *> rules: [DOC-A.1-123, GR-8.8.1.2-1]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4641 review R1-1: a floating-point edited receiver
      *> may carry a 1 to 36 digit significand (PICTURE, §2023:13.18.40.3 SR15; cite.py
      *> OK), so the final-transfer SDIDI quotient must not be jammed
      *> to an odd 34th digit for it: the receiver would read the jam
      *> as exact. 2.0E0 / 9.0E0 = .2222... (non-terminating): a
      *> 34-digit significand holds 34 twos and a 33-digit one 33 twos.
      *> EXPECTED, DERIVED (Python Decimal): 2/9 = .222222...
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4641FLOATEDQUOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F1  PIC +.9(33)E+99.
       01 F2  PIC +.9(34)E+99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE F1 = 2.0E0 / 9.0E0
           DISPLAY "F1 " F1
           COMPUTE F2 = 2.0E0 / 9.0E0
           DISPLAY "F2 " F2
           GOBACK.
       END PROGRAM PB4641FLOATEDQUOT.
      *>--- test
      *> id: pb4975_float_edited_wide_significand_quotient
      *> rules: [DOC-A.1-123, GR-8.8.1.2-1]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> Accepted from 2014 (kb/Work PB5613): a literal here has a significand of more than 31 digits or an exponent of four
      *> digits, which §2002:8.3.1.2.2.2 refuses at 2002 (31 digits, a maximum of three exponent digits).
      *> kb/Work PB4975: a floating-point edited receiver may carry a
      *> 1 to 36 digit significand (PICTURE, §2023:13.18.40.3 SR15; cite.py OK), and
      *> the arithmetic value is rounded ONCE into the resultant
      *> (14.7.4.3 GR2 truncates with no ROUNDED phrase, GR4 rounds
      *> to the nearest value). A quotient reduced to 34 digits first
      *> rounded twice for a 33 to 36 digit significand.
      *> The exact quotient of 9.99...9E-1 (34 nines) by 2.0E0 is
      *> .49999999999999999999999999999999995 (35 digits).
      *>   F33  truncated at 33 digits: a 4 and 32 nines
      *>   F33R ROUNDED at 33 digits: the 34th digit is 9: up to .5
      *>   F34  truncated at 34 digits: a 4 and 33 nines
      *>   F34R ROUNDED at 34 digits: the 35th digit is an exact 5:
      *>        away from zero is up to .5
      *>   F35  holds all 35 digits; F36 holds them and a final 0
      *> The same quotient from an exact wide dividend, A * A / D with
      *> A = 123456789012345678901 and D = 7:
      *>   2.17736839331983382149106193793237093(...) E+39
      *> truncated at 36 digits ...093, rounded ...094; at 34
      *> digits ...370 and ...371.
      *> EXPECTED, DERIVED (Python Decimal and Fraction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4975WIDEQUOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    PIC 9(21) VALUE 123456789012345678901.
       01 D    PIC 9 VALUE 7.
       01 F33  PIC +.9(33)E+99.
       01 F33R PIC +.9(33)E+99.
       01 F34  PIC +.9(34)E+99.
       01 F34R PIC +.9(34)E+99.
       01 F35  PIC +.9(35)E+99.
       01 F36  PIC +.9(36)E+99.
       01 E34  PIC +.9(34)E+99.
       01 E34R PIC +.9(34)E+99.
       01 E36  PIC +.9(36)E+99.
       01 E36R PIC +.9(36)E+99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE F33 = 9.999999999999999999999999999999999E-1 / 2.0E0
           DISPLAY "F33  " F33
           COMPUTE F33R ROUNDED =
               9.999999999999999999999999999999999E-1 / 2.0E0
           DISPLAY "F33R " F33R
           COMPUTE F34 = 9.999999999999999999999999999999999E-1 / 2.0E0
           DISPLAY "F34  " F34
           COMPUTE F34R ROUNDED =
               9.999999999999999999999999999999999E-1 / 2.0E0
           DISPLAY "F34R " F34R
           COMPUTE F35 = 9.999999999999999999999999999999999E-1 / 2.0E0
           DISPLAY "F35  " F35
           COMPUTE F36 = 9.999999999999999999999999999999999E-1 / 2.0E0
           DISPLAY "F36  " F36
           COMPUTE E34 = A * A / D
           DISPLAY "E34  " E34
           COMPUTE E34R ROUNDED = A * A / D
           DISPLAY "E34R " E34R
           COMPUTE E36 = A * A / D
           DISPLAY "E36  " E36
           COMPUTE E36R ROUNDED = A * A / D
           DISPLAY "E36R " E36R
           GOBACK.
       END PROGRAM PB4975WIDEQUOT.
      *>--- test
      *> id: pb4975_float_edited_wide_significand_quotient_85
      *> rules: [DOC-A.1-123, GR-8.8.1.2-1]
      *>---
      *> kb/Work PB4975: the floating-point numeric-edited PICTURE of
      *> pb4975_float_edited_wide_significand_quotient was
      *> introduced by COBOL-2002 (13.18.40.4 GR13 b). Under --std 85
      *> the program is refused at the item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4975WIDEQUOT85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F34  PIC +.9(34)E+99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE F34 = 1 / 3
           STOP RUN.
      *>--- test
      *> id: pb4592_exact_past_the_wide_form_standard_decimal
      *> rules: [DOC-A.1-123, GR-8.8.1.2-6]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4592: the STANDARD-DECIMAL twin of
      *> pb4592_exact_past_the_wide_form. Under ARITHMETIC IS
      *> STANDARD-DECIMAL ISO 8.8.1.5.2 1): "If the operand value
      *> cannot be expressed exactly in an SDIDI, the value is rounded
      *> according to the rules in 11.9.11" and 8.8.1.5.3 performs the
      *> operations as ISO/IEC 60559 does (cite.py: OK for both), so
      *> every operand is the decimal128 image P' of the 39-digit P
      *> (round NEAREST-EVEN, 34 digits) and the standard FIXES the
      *> values: round34(P' ** 2) / P' rounds back to P', so
      *> W1 = P' - P' = 0, and P' + 1.0E-50 rounds to P', so
      *> W2 = P' - P' = 0.0000. The native fix must not move them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4592SDEC.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(18) VALUE 999999999999999999.
       01 K3  PIC 999 VALUE 999.
       01 R   PIC S9(9).
       01 RV  PIC S9(9)V9(4).
       PROCEDURE DIVISION.
           COMPUTE R = (BIG * BIG * K3 * 1.0E0) ** 2 / (BIG * BIG * K3)
                       - BIG * BIG * K3
           DISPLAY "SDW1  " R
           COMPUTE RV = (BIG * BIG * K3 + 1.0E-50) - BIG * BIG * K3
           DISPLAY "SDW2  " RV
           GOBACK.
       END PROGRAM PB4592SDEC.
      *>--- test
      *> id: pb4729_sum_whose_alignment_leaves_the_integer_lane
      *> rules: [DOC-A.1-123, GR-8.8.1.2-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4729 (review round 1, R1-7): a native sum or difference of operands whose PICTURE digit bounds are known, and whose
      *> alignment to the common scale needs more than 38 digits, is exact.
      *>
      *> ISO 8.8.1.3: "Native arithmetic is an implementor-defined method of evaluating an arithmetic expression" (cite.py: OK 8.8.1.3);
      *> 14.7.5 5): "if native arithmetic is in effect and the implementor defines that the range of values allowed for the intermediate
      *> data item is to be checked" (cite.py: OK 14.7.5 5)), and the range WiseOwl COBOL checks is the SDIDI's, |value| < 10^6145
      *> (docs/CONFORMANCE.md DOC-A.1-123, owner 2026-11-04). D = 1000000000000000001 (19 digits) beside F = 1.01 (V9(30), 31 digits) aligns D to 30 fraction digits - a
      *> 49-digit integer - which is past any 128-bit lane although D + F is the plain 1000000000000000002.01.
      *> Python integers and Decimal give every value below.
      *>   S1  R2 = D + F stores the sum's low-order nine integer digits, 000000002 (an unchecked store keeps the low-order digits)
      *>   S2  R3 = D - F = 999999999999999999.99 stores 999999999.99
      *>   S3  R1 = (D * E) + (E / H), E = 123.4567, H = 7: D * E = 123456700000000000123.4567, E / H = 17.63667142857142857...;
      *>       the sum 123456700000000000141.0933714285714... truncated at the receiver's ten places keeps its low-order 15 integer digits:
      *>       +700000000000141.0933714285
      *>   S4  the same sum as a relation: D + F > D is TRUE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4729ADD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D  PIC 9(19) VALUE 1000000000000000001.
       01 F  PIC 9V9(30) VALUE 1.010000000000000000000000000000.
       01 E  PIC 9(3)V9(4) VALUE 123.4567.
       01 H  PIC 9(5) VALUE 7.
       01 R2 PIC 9(9).
       01 R3 PIC 9(9)V99.
       01 R1 PIC S9(15)V9(10).
       PROCEDURE DIVISION.
           COMPUTE R2 = D + F
           DISPLAY "S1 " R2
           COMPUTE R3 = D - F
           DISPLAY "S2 " R3
           COMPUTE R1 = (D * E) + (E / H)
           DISPLAY "S3 " R1
           IF D + F > D DISPLAY "S4 TRUE" ELSE DISPLAY "S4 FALSE" END-IF
           GOBACK.
       END PROGRAM PB4729ADD.
      *>--- test
      *> id: pb4752_sum_with_an_unbounded_or_container_operand_leaves_the_lane
      *> rules: [DOC-A.1-123, GR-8.8.1.2-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4752: a native sum or difference whose ALIGNMENT to the common scale leaves the 38 digits of the Int128 lane is
      *> exact whatever the bound of its operands is known to be - an intrinsic function's value has no bound of its own and a
      *> 16-byte container is bounded only by the carrier's 39 digits - as it is for operands of known PICTURE bound (kb/Work PB4729).
      *>
      *> ISO 8.8.1.3: "Native arithmetic is an implementor-defined method of evaluating an arithmetic expression" (cite.py: OK 8.8.1.3);
      *> 14.7.5 5): "if native arithmetic is in effect and the implementor defines that the range of values allowed for the intermediate
      *> data item is to be checked" (cite.py: OK 14.7.5 5)), and the range WiseOwl COBOL checks is the SDIDI's, |value| < 10^6145
      *> (docs/CONFORMANCE.md DOC-A.1-123). D = 1000000000000000001 beside F = 1.01 (V9(30)) aligns D to 30 fraction digits, a 49-digit
      *> integer, past any 128-bit lane although the sum is the plain 1000000000000000002.01. Python integers and Decimal give each value.
      *>   S1  FUNCTION INTEGER (D) + F is 1000000000000000002.01 (INTEGER has no digit bound of its own)
      *>   S2  F + FUNCTION ABS (D) is the same sum, the operands swapped
      *>   S3  FUNCTION ABS (D) - F is 999999999999999999.99
      *>   S4  C = 9999999999999999999 (PIC S9(19) COMP-5, a 16-byte container: bound 39) + G = 1.25 is
      *>       10000000000000000000.25, which aligned to two places is a 41-digit integer
      *>   S5  the same sum as a relation: C + G > C is TRUE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4752ADD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D  PIC 9(19) VALUE 1000000000000000001.
       01 F  PIC 9V9(30) VALUE 1.010000000000000000000000000000.
       01 C  PIC S9(19) COMP-5 VALUE 9999999999999999999.
       01 G  PIC 9V99 VALUE 1.25.
       01 R1 PIC 9(19)V99.
       01 R2 PIC 9(19)V99.
       01 R3 PIC 9(19)V99.
       01 R4 PIC 9(20)V99.
       PROCEDURE DIVISION.
           COMPUTE R1 = FUNCTION INTEGER (D) + F
           DISPLAY "S1 " R1
           COMPUTE R2 = F + FUNCTION ABS (D)
           DISPLAY "S2 " R2
           COMPUTE R3 = FUNCTION ABS (D) - F
           DISPLAY "S3 " R3
           COMPUTE R4 = C + G
           DISPLAY "S4 " R4
           IF C + G > C DISPLAY "S5 TRUE" ELSE DISPLAY "S5 FALSE" END-IF
           GOBACK.
       END PROGRAM PB4752ADD.
      *>--- test
      *> id: func_expr_arg
      *> rules: [GR-8.8.1.2-2, GR-8.8.1.2-3]
      *> accept: [85, 2014]
      *>---
      *> P7 Step 12 probe - FUNCTION arguments are real arithmetic expressions (ISO 8.4.3.2 SR8):
      *> compound arguments with * / ** and parentheses (8.8.1; ** folds LEFT per 8.8.1.2 r3), the
      *> 8.7.1/8.3.3.3.2 space-vs-adjacent sign discrimination (MAX(A -4) = two args, MAX(A - 4) = one),
      *> table(ALL) expansion (15.3) beside expression args, and string-channel numeric arguments
      *> (division + numeric-edited de-edit through the ONE expression renderer - the deleted static
      *> channel could render neither).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNEXPARG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 12.
       01 B PIC 9(3) VALUE 4.
       01 C PIC 9(3) VALUE 5.
       01 ARR VALUE "40537".
           02 IND OCCURS 5 TIMES PIC 9.
      *> ⛔ THE NUMERIC-EDITED CASE THAT USED TO SIT HERE IS GONE, AND IS NOW A NEGATIVE
      *> FIXTURE (pb1-numeric-edited-arith-operand). It read
      *>     COMPUTE R = FUNCTION ORD(FUNCTION CHAR(WS-ED))   *> WS-ED PIC Z9
      *> and asserted that a numeric-edited item de-edits as an arithmetic operand. Owner
      *> decision 2026-08-02: it does not. 8.8.1.1 admits "an identifier referencing a
      *> NUMERIC data item"; 8.5.2.13 calls a numeric-edited item a "numeric-edited data
      *> item" - a distinct defined term - and 8.5.2.1 Table 2 puts that category in class
      *> ALPHANUMERIC or NATIONAL, never numeric. De-editing is granted by the MOVE rules
      *> (14.9.25.4 GR6d1) and nowhere extended to arithmetic. The rest of this golden is
      *> untouched: FUNCTION arguments ARE real arithmetic expressions (8.4.3.2 SR8), which
      *> is what it exists to pin.
       01 R PIC 9(5).
       01  R-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MAX(A / B, C).
           MOVE R TO R-E
           DISPLAY "DIV=" R-E.
           COMPUTE R = FUNCTION MAX(A * B, (C + 1) / 2, 3 + 4).
           MOVE R TO R-E
           DISPLAY "CMPD=" R-E.
           COMPUTE R = FUNCTION MAX(2 ** 3 ** 2, 1).
           MOVE R TO R-E
           DISPLAY "POW=" R-E.
           COMPUTE R = FUNCTION MAX(A -4).
           MOVE R TO R-E
           DISPLAY "ADJ=" R-E.
           COMPUTE R = FUNCTION MAX(A - 4).
           MOVE R TO R-E
           DISPLAY "SUB=" R-E.
           COMPUTE R = FUNCTION MAX(-4 7).
           MOVE R TO R-E
           DISPLAY "SGN=" R-E.
           COMPUTE R = FUNCTION SUM(IND(ALL)) + FUNCTION MIN(A / B, 2).
           MOVE R TO R-E
           DISPLAY "ALL=" R-E.
           COMPUTE R = FUNCTION ORD(FUNCTION CHAR(66 / 2 + 1)).
           MOVE R TO R-E
           DISPLAY "ORD=" R-E.
           EXIT PROGRAM.
       END PROGRAM FNEXPARG.
      *>--- test
      *> id: pb158_arith_precedence_spine
      *> rules: [GR-8.8.1.2-2, GR-8.8.1.2-4]
      *> accept: [85, 2002, 2014, 2023]
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB158APS.
      *> kb/Work PB158 - THE 8.8.1.2 PRECEDENCE SPINE, PINNED IN ONE
      *> LABELLED GOLDEN. EVERY EXPECTED VALUE IS DERIVED FROM GR2's
      *> HIERARCHY (1st UNARY +/-, 2nd EXPONENTIATION, 3rd MULTIPLY
      *> AND DIVIDE, 4th ADD AND SUBTRACT) AND GR3 (CONSECUTIVE
      *> OPERATIONS OF THE SAME LEVEL EXECUTE LEFT TO RIGHT), NOT
      *> FROM A RUN.
      *>
      *> R1  - 2 ** 2      = 4    RANK 1 OVER RANK 2. UNARY MINUS
      *>                          OUTRANKS EXPONENTIATION, SO THIS IS
      *>                          (-2)**2, NOT -(2**2). THIS IS COBOL'S
      *>                          ONE INVERSION OF THE MAINSTREAM
      *>                          CONVENTION AND NOTHING PINNED IT
      *>                          ANYWHERE BEFORE THIS GOLDEN.
      *> R2  2 ** 3 * 4    = 32   RANK 2 OVER RANK 3: (2**3)*4.
      *> R3  2 + 3 * 4     = 14   RANK 3 OVER RANK 4: 2+(3*4).
      *> R4  2 ** 3 ** 2   = 64   GR3 LEFT FOLD ON **: (2**3)**2.
      *>                          A RIGHT FOLD WOULD GIVE 512.
      *> R5  (2 + 3) * 4   = 20   GR1 PARENTHESES BEAT PRECEDENCE -
      *> R6  2 + 3 * 4     = 14   ITS DISCRIMINATOR, SAME OPERANDS.
      *> R7  8 / 4 / 2     = 1    GR3 LEFT FOLD ON / : (8/4)/2.
      *>                          A RIGHT FOLD WOULD GIVE 4.
      *>
      *> R8/R9 ARE GR7's CONTRAST: "ARITHMETIC EXPRESSIONS ALLOW THE
      *> USER TO COMBINE ARITHMETIC OPERATIONS WITHOUT THE
      *> RESTRICTIONS ON COMPOSITE OF OPERANDS AND RECEIVING DATA
      *> ITEMS." THE WIDE COMPUTE IS LEGAL BECAUSE OF THAT RULE; THE
      *> SAME OPERANDS THROUGH ADD ARE SUBJECT TO 14.9.2's COMPOSITE
      *> RULE INSTEAD. BOTH MUST PRODUCE THE SAME ARITHMETIC ANSWER.
      *>
      *> R10-R12 ARE TABLE 3 'P' CELLS THAT MUST KEEP COMPILING - THE
      *> OVER-REJECTION GUARD FOR THE COBOL1719 SCREEN. ROW
      *> '+ - * / **' x COLUMN 'UNARY' = P, SO A BINARY OPERATOR MAY
      *> BE FOLLOWED BY A UNARY SIGN; ROW '(' x COLUMN 'UNARY' = P;
      *> AND ROW 'UNARY' x COLUMN 'IDENTIFIER OR LITERAL' = P, WHICH
      *> IS WHAT '- -2' IS (8.3.3.3.2 RULE 2 PUTS THE ADJACENT SIGN
      *> INSIDE THE LITERAL).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(4) VALUE 5.
       01 B PIC S9(4) VALUE 3.
       01 W1 PIC S9(9) VALUE 123456789.
       01 W2 PIC S9(9) VALUE 987654321.
       01 R PIC S9(9) VALUE 0.
       01 WD PIC S9(18) VALUE 0.
       01  R-E PIC +999999999.
       01  WD-E PIC +999999999999999999.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = - 2 ** 2
           MOVE R TO R-E
           DISPLAY "R1=" R-E
           COMPUTE R = 2 ** 3 * 4
           MOVE R TO R-E
           DISPLAY "R2=" R-E
           COMPUTE R = 2 + 3 * 4
           MOVE R TO R-E
           DISPLAY "R3=" R-E
           COMPUTE R = 2 ** 3 ** 2
           MOVE R TO R-E
           DISPLAY "R4=" R-E
           COMPUTE R = (2 + 3) * 4
           MOVE R TO R-E
           DISPLAY "R5=" R-E
           COMPUTE R = 2 + 3 * 4
           MOVE R TO R-E
           DISPLAY "R6=" R-E
           COMPUTE R = 8 / 4 / 2
           MOVE R TO R-E
           DISPLAY "R7=" R-E
           COMPUTE WD = W1 + W2 - W1
           MOVE WD TO WD-E
           DISPLAY "R8=" WD-E
           MOVE 0 TO WD
           ADD W1 W2 GIVING WD
           SUBTRACT W1 FROM WD
           MOVE WD TO WD-E
           DISPLAY "R9=" WD-E
           COMPUTE R = A - - B
           MOVE R TO R-E
           DISPLAY "R10=" R-E
           COMPUTE R = - (A + B)
           MOVE R TO R-E
           DISPLAY "R11=" R-E
           COMPUTE R = - -2
           MOVE R TO R-E
           DISPLAY "R12=" R-E
           EXIT PROGRAM.
       END PROGRAM PB158APS.
      *>--- test
      *> id: pb3538_zero_operand_precision
      *> rules: [GR-8.8.1.2-3, GR-11.9.11.2-1]
      *> accept: [2014, 2023]
      *>---
      *> kb/Work PB3538 branch review finding R5-1: a ZERO operand
      *> carries its places like any other value. A function's
      *> returned value has the precision it is held at
      *> (CONFORMANCE.md DOC-A.1-123), and a sum is held at the larger
      *> of its operands' places, a zero operand included, as
      *> 8.8.1.5.3 performs the sum by ISO/IEC 60559 5.4.1 (the
      *> preferred exponent of an exact sum is the smaller one), so
      *> 0.000 + 2.5 is 2.500 (3 places) exactly as 0.001 + 2.5 is
      *> 2.501. The sum with a zero term used to be held at the other
      *> operand's places (1), so the outcome flipped on the VALUE of
      *> the operand. 8.8.4.2.4 compares the algebraic values "by the
      *> rules of native arithmetic"; 8.8.1.2 3) evaluates left to
      *> right: the quotient first, then the product.
      *>   ZITM ZSUM   ABS (Z + NUMVAL ("2.5")) with Z PIC 9V999 VALUE
      *>          0, and ABS (NUMVAL ("0.000") + NUMVAL ("2.5")):
      *>          2.500 at 3 places, w = 3 + 14 = 17, 2.500 / 3 is
      *>          0.83333333333333333, times 10 ** 15 is
      *>          833333333333333.33 > 833333333333333: GREATER (at
      *>          1 place, w = 15, it was 833333333333333: NOT GREATER);
      *>   NZ     ABS (NUMVAL ("0.001") + NUMVAL ("2.5")) = 2.501,
      *>          3 places: GREATER (the nonzero spelling never moved);
      *>   ZDIF   ABS (NUMVAL ("2.5") - Z) = 2.500, 3 places: GREATER;
      *>   ZCAN   ABS (NUMVAL ("1.250") - NUMVAL ("1.250") +
      *>          NUMVAL ("2.5")): the cancelled difference is 0.000,
      *>          held at 3 places, and so is the sum: GREATER;
      *>   ZMUL   ABS (Z * NUMVAL ("1.0") + NUMVAL ("2.5")): the zero
      *>          product is held at 3 + 1 = 4 places, the sum at 4,
      *>          w = 18: GREATER;
      *>   ZEQ    the ZITM spelling equals the
      *>          fixed-point 2.500 / 3 * 10 ** 15: EQUAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3538ZP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z    PIC 9V999 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION ABS (Z + FUNCTION NUMVAL ("2.5"))
                 / 3 * 1000000000000000 > 833333333333333
              DISPLAY "ZITM GREATER"
           ELSE
              DISPLAY "ZITM NOT GREATER"
           END-IF.
           IF FUNCTION ABS (FUNCTION NUMVAL ("0.000")
                 + FUNCTION NUMVAL ("2.5")) / 3 * 1000000000000000
                 > 833333333333333
              DISPLAY "ZSUM GREATER"
           ELSE
              DISPLAY "ZSUM NOT GREATER"
           END-IF.
           IF FUNCTION ABS (FUNCTION NUMVAL ("0.001")
                 + FUNCTION NUMVAL ("2.5")) / 3 * 1000000000000000
                 > 833333333333333
              DISPLAY "NZ GREATER"
           ELSE
              DISPLAY "NZ NOT GREATER"
           END-IF.
           IF FUNCTION ABS (FUNCTION NUMVAL ("2.5") - Z)
                 / 3 * 1000000000000000 > 833333333333333
              DISPLAY "ZDIF GREATER"
           ELSE
              DISPLAY "ZDIF NOT GREATER"
           END-IF.
           IF FUNCTION ABS (FUNCTION NUMVAL ("1.250")
                 - FUNCTION NUMVAL ("1.250")
                 + FUNCTION NUMVAL ("2.5")) / 3 * 1000000000000000
                 > 833333333333333
              DISPLAY "ZCAN GREATER"
           ELSE
              DISPLAY "ZCAN NOT GREATER"
           END-IF.
           IF FUNCTION ABS (Z * FUNCTION NUMVAL ("1.0")
                 + FUNCTION NUMVAL ("2.5")) / 3 * 1000000000000000
                 > 833333333333333
              DISPLAY "ZMUL GREATER"
           ELSE
              DISPLAY "ZMUL NOT GREATER"
           END-IF.
           IF FUNCTION ABS (Z + FUNCTION NUMVAL ("2.5"))
                 / 3 * 1000000000000000
                 = 2.500 / 3 * 1000000000000000
              DISPLAY "ZEQ EQUAL"
           ELSE
              DISPLAY "ZEQ NOT EQUAL"
           END-IF.
           GOBACK.
       END PROGRAM PB3538ZP.
      *>--- test
      *> id: pb3538_float_literal_precision
      *> rules: [GR-8.8.1.2-3, GR-14.7.4.3-2]
      *> accept: [2002, 2014, 2023]
      *>---
      *> kb/Work PB3538 branch review finding R3-1: a nested quotient
      *> is truncated at the documented native precision (CONFORMANCE.md
      *> DOC-A.1-123: the receiver's or the operands' fraction digits,
      *> whichever is more, plus 14). A floating-point literal has the
      *> fraction digits it is written at, its significand's places
      *> less its exponent (1.0E-15 is 0.0000000000000010, 16; 2.5E0
      *> has 1; review finding R4-1), the same as the fixed-point
      *> literal of those digits; it was given 0, so its quotient was
      *> truncated at 14 places and the literal's notation changed the
      *> value. 8.8.4.2.4 compares the algebraic values "by the rules
      *> of native arithmetic"; 8.8.1.2 3) evaluates left to right.
      *>   FLT    1.0E-15 / 2 at w = 30 is 5E-16 > 0: GREATER;
      *>   NOTE   1.0E-15 / 2 equals 0.000000000000001 / 2 (w = 29),
      *>          both 5E-16;
      *>   TINY   1.0E-15 / 3 / 3 equals L (PIC V9(16), the same
      *>          16 written places) / 3 / 3, both at w = 30;
      *>   ONE    2.5E0 / 7 * 7 equals 2.5 / 7 * 7: both at w = 15
      *>          (no receiver: 1 + 14), 2.499999999999999.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3538FLP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T    PIC 9 VALUE 3.
       01 L    PIC V9(16) VALUE 0.0000000000000010.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF 1.0E-15 / 2 > 0
              DISPLAY "FLT GREATER"
           ELSE
              DISPLAY "FLT NOT GREATER"
           END-IF.
           IF 1.0E-15 / 2 = 0.000000000000001 / 2
              DISPLAY "NOTE EQUAL"
           ELSE
              DISPLAY "NOTE NOT EQUAL"
           END-IF.
           IF 1.0E-15 / T / T = L / T / T
              DISPLAY "TINY EQUAL"
           ELSE
              DISPLAY "TINY NOT EQUAL"
           END-IF.
           IF 2.5E0 / 7 * 7 = 2.5 / 7 * 7
              DISPLAY "ONE EQUAL"
           ELSE
              DISPLAY "ONE NOT EQUAL"
           END-IF.
           GOBACK.
       END PROGRAM PB3538FLP.
