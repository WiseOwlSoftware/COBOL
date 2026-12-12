      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f35_01
      *> rules: [1989-AR-A.2.10.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.10.3 AR1 - "Argument-1 must be class numeric." The
      *> permitted form: COS takes a numeric argument, and
      *> §1989:A.2.2 AR1 says of a numeric argument "An arithmetic
      *> expression must be specified." - so a numeric literal, a
      *> numeric data item and an arithmetic expression over one are
      *> each legal and each must be accepted at 85 and evaluated.
      *> §1989:A.2.3 GR2: a numeric function "may be used only in an
      *> arithmetic expression", hence COMPUTE. Values:
      *> §1989:A.2.10.4 RV1, the cosine of argument-1 in radians,
      *> rounded to four places, edited:
      *>   COS(0)            = 1             -> " 1.0000" (literal)
      *>   COS(W-ZERO = 0)   = 1             -> " 1.0000" (data item)
      *>   COS(3.14159265)   = -1 + 1.8E-17  -> "-1.0000" (data item)
      *>   COS(W-PI / 2) = COS(1.570796325) = 1.8E-9    -> " 0.0000"
      *>   COS(W-PI / 3) = COS(1.04719755) = 0.500000001 -> " 0.5000"
      *> Each leg fails if the argument form is refused at 85 or the
      *> expression's value is not the argument the function evaluates.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3501.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-ZERO   PIC S9V9(8) VALUE 0.
       01  W-PI     PIC S9V9(8) VALUE 3.14159265.
       01  W-R      PIC S9V9(4).
       01  W-E      PIC -9.9999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-R ROUNDED = FUNCTION COS (0).
           MOVE W-R TO W-E.
           DISPLAY "LITERAL=" W-E.
           COMPUTE W-R ROUNDED = FUNCTION COS (W-ZERO).
           MOVE W-R TO W-E.
           DISPLAY "ITEM-0=" W-E.
           COMPUTE W-R ROUNDED = FUNCTION COS (W-PI).
           MOVE W-R TO W-E.
           DISPLAY "ITEM-PI=" W-E.
           COMPUTE W-R ROUNDED = FUNCTION COS (W-PI / 2).
           MOVE W-R TO W-E.
           DISPLAY "EXPR-PI/2=" W-E.
           COMPUTE W-R ROUNDED = FUNCTION COS (W-PI / 3).
           MOVE W-R TO W-E.
           DISPLAY "EXPR-PI/3=" W-E.
           EXIT PROGRAM.
       END PROGRAM G85F3501.
      *>--- test
      *> id: g85_f34_03
      *> rules: [1989-FMT-A.2.10.2]
      *> accept: [85]
      *>---
      *> §1989:A.2.10.2 - FUNCTION COS ( argument-1 ), argument-1 as a
      *> literal, an identifier and an arithmetic expression
      *> (§1989:A.2.2). §1989:A.2.10.4 RV1: an approximation of the
      *> cosine in [-1, +1]; cos(0) = 1, cos(3.14159265) =
      *> -0.99999999.., cos(1.570796325) = 0.0000000016.. (R truncates
      *> to 6 places), each pinned by a narrow range. A leg fails if the
      *> format is refused or the value leaves its range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3403.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R  PIC S9V9(6).
       01  X  PIC S9V9(8) VALUE 3.14159265.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION COS ( 0 ).
           IF R NOT < 0.999999 AND R NOT > 1
               DISPLAY "COS-LIT OK"
           ELSE
               DISPLAY "COS-LIT BAD"
           END-IF.
           COMPUTE R = FUNCTION COS ( X ).
           IF R NOT < -1 AND R NOT > -0.999999
               DISPLAY "COS-ID OK"
           ELSE
               DISPLAY "COS-ID BAD"
           END-IF.
           COMPUTE R = FUNCTION COS ( X / 2 ).
           IF R NOT < -0.000001 AND R NOT > 0.000001
               DISPLAY "COS-EXPR OK"
           ELSE
               DISPLAY "COS-EXPR BAD"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM G85F3403.
      *>--- test
      *> id: 1989-GR-A_2_10_1-p1
      *> rules: [1989-GR-A.2.10.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.10.1 p1 (CODASYL COBOL JOURNAL OF DEVELOPMENT 1978).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-20.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> s-20 probe cos-85: COS value; type numeric (arithmetic use; INTEGER(...) as integer argument is the control)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(8)V9(6).
       01 I PIC S9(9).
       01 N PIC S9(9).
       01 X PIC X(30).
       01 A1 PIC A(3) VALUE "ABC".
       01 A2 PIC A(3) VALUE "ABD".
       01 OK PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
           COMPUTE R ROUNDED = FUNCTION COS(0).
           IF R = 1
               DISPLAY "OK   COS value 1"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL COS value 1"
           END-IF.
           COMPUTE R ROUNDED = FUNCTION COS(1).
           IF R = 0.540302
               DISPLAY "OK   COS value 2"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL COS value 2"
           END-IF.
           COMPUTE R ROUNDED = FUNCTION COS(0) * 2 - FUNCTION COS(0).
           IF R = 1
               DISPLAY "OK   COS in arithmetic expression"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL COS in arithmetic expression"
           END-IF.
           COMPUTE I = FUNCTION MOD(FUNCTION INTEGER(FUNCTION COS(0))
               7).
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PCOS.
      *>--- test
      *> id: w85_pb1041_trig_log_arc_exact_argument
      *> rules: [1989-RV-A.2.10.4-1, 1989-RV-A.2.21.4-1, 1989-RV-A.2.39.4-1, 1989-RV-A.2.43.4-1, 1989-RV-A.2.5.4-1, 1989-RV-A.2.6.4-1, 1989-RV-A.2.6.4-2, 1989-RV-A.2.7.4-1]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   pb1041_trig_log_arc_exact_argument, whose rows are the
      *>   later editions' successors of the 1985 rows named in
      *>   `rules`.
      *>   §1989:A.2.10.4 RV1 "The returned value is the
      *>     approximation of the cosine of argument-1 and is
      *>     greater"
      *>   §1989:A.2.21.4 RV1 "The returned value is the
      *>     approximation of the logarithm to the base 10 of"
      *>   §1989:A.2.39.4 RV1 "The returned value is the
      *>     approximation of the sine of argument-1 and is
      *>     greater"
      *>   §1989:A.2.43.4 RV1 "The returned value is the
      *>     approximation of the tangent of argument-1."
      *>   §1989:A.2.5.4 RV1 "The returned value is the
      *>     approximation of the arccosine of argument-1 and is
      *>     greater"
      *>   §1989:A.2.6.4 RV1 "When the value of argument-1 is
      *>     zero, the value of the function is the"
      *>   §1989:A.2.6.4 RV2 "When the value of argument-1 is not
      *>     zero, the value of the function is"
      *>   §1989:A.2.7.4 RV1 "The returned value is the
      *>     approximation of the arcsine of argument-1 and is
      *>     greater"
      *> kb/Work PB1041 - SIN / COS / TAN, LOG / LOG10 and ACOS / ASIN of
      *> an EXACT argument where the function is ILL-CONDITIONED.
      *> 15.82.4 r1 / 15.20.4 r1 / 15.89.4 r1: "The returned value is the
      *> approximation of the sine [cosine / tangent] of argument-1";
      *> 15.55.4 r1 / 15.56.4 r1 and 15.8.4 r1 / 15.10.4 r1 say the same
      *> of the logarithm and the arccosine / arcsine. Argument-1 is the
      *> EXACT value the 18-digit item holds. Near a multiple of pi/2 the
      *> sine / cosine / tangent is (plus or minus) the RESIDUE x - k*pi/2
      *> or its reciprocal, ln x is x - 1 near 1, and arccos x is
      *> sqrt(2(1 - x)) near 1 - so narrowing the argument to binary64
      *> first (P becomes 3.141592653589793116, pi to 16 places) answered
      *> for a DIFFERENT argument. Expected values: Python decimal at 140
      *> digits, pi by Machin (an oracle independent of the compiler),
      *> scaled by a power of ten and ROUNDED (14.7.4.3) into the edited
      *> receiver; "was" is the value before the fix.
      *>   SIN-P   =   8.4626433832795 E-18  sin(3.14159265358979323)
      *>           = pi - P = 8.46264338327950288E-18 (was 122.46... E-18)
      *>   SIN-NP  =  -8.4626433832795 E-18  sin is odd
      *>   COS-H   =  -0.76867830836025 E-18 cos(1.57079632679489662)
      *>           = -(H - pi/2) (was +61.23... E-18)
      *>   TAN-H   =  -1.30093432990611 E+18 -1/(H - pi/2) (was 0.0163 E+18)
      *>   SIN-T   =  -1.00000000000000      3pi/2 + 2.3E-18: the control
      *>   COS-T   =   2.3060349250807 E-18  (was -183.69... E-18)
      *>   TAN-T   =  -4.33644776635369 E+17 (was 0.0544 E+17)
      *>   SIN-B   =  -0.99885284043482      sin(123456789012345678)
      *>           (was +0.45921144118165, the sine of its binary64)
      *>   LOG-L   =  10.00000000000000 E-18 ln(1.00000000000000001) (was 0)
      *>   LOG-M   = -10.00000000000000 E-18 ln(0.99999999999999999) (was 0)
      *>   L10-L   =   4.34294481903252 E-18 log10(1.00000000000000001)
      *>   ACOS-M  =   4.47213595499958 E-9  arccos(0.99999999999999999)
      *>           = sqrt(2E-17) (was 0)
      *>   ACOS-NM =   3.14159264911766      pi - 4.47E-9 (was 3.14159265358979)
      *>   ASIN-M  =   1.57079632232276      pi/2 - 4.47E-9 (was 1.57079632679490)
      *>   ASIN-NM =  -1.57079632232276
      *>   SIN-1   =   0.84147098480790      an ordinary argument: unchanged
      *>   ANN-T   =   0.08333333333333      ANNUITY(1E-17 12), 15.9.4 1) b):
      *>           1/12 + 13/24 * 1E-17 (kb/Work PB1310 - was 0: 1 + rate
      *>           was formed in binary64, where it is exactly 1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1041EXACT8585.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P    PIC 9V9(17)  VALUE 3.14159265358979323.
       01 NP   PIC S9V9(17) VALUE -3.14159265358979323.
       01 H    PIC 9V9(17)  VALUE 1.57079632679489662.
       01 T    PIC 9V9(17)  VALUE 4.71238898038468986.
       01 B    PIC 9(18)    VALUE 123456789012345678.
       01 L    PIC 9V9(17)  VALUE 1.00000000000000001.
       01 M    PIC S9V9(17) VALUE 0.99999999999999999.
       01 NM   PIC S9V9(17) VALUE -0.99999999999999999.
       01 ONE  PIC 9        VALUE 1.
       01 TR   PIC V9(17)   VALUE .00000000000000001.
       01 W13  PIC -9(3).9(13).
       01 W14  PIC -9(3).9(14).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE W13 ROUNDED =
               FUNCTION SIN(P) * 1000000000 * 1000000000
           DISPLAY "SIN-P   =" W13
           COMPUTE W13 ROUNDED =
               FUNCTION SIN(NP) * 1000000000 * 1000000000
           DISPLAY "SIN-NP  =" W13
           COMPUTE W14 ROUNDED =
               FUNCTION COS(H) * 1000000000 * 1000000000
           DISPLAY "COS-H   =" W14
           COMPUTE W14 ROUNDED =
               FUNCTION TAN(H) / 1000000000 / 1000000000
           DISPLAY "TAN-H   =" W14
           COMPUTE W14 ROUNDED = FUNCTION SIN(T)
           DISPLAY "SIN-T   =" W14
           COMPUTE W13 ROUNDED =
               FUNCTION COS(T) * 1000000000 * 1000000000
           DISPLAY "COS-T   =" W13
           COMPUTE W14 ROUNDED =
               FUNCTION TAN(T) / 100000000000000000
           DISPLAY "TAN-T   =" W14
           COMPUTE W14 ROUNDED = FUNCTION SIN(B)
           DISPLAY "SIN-B   =" W14
           COMPUTE W14 ROUNDED =
               FUNCTION LOG(L) * 1000000000 * 1000000000
           DISPLAY "LOG-L   =" W14
           COMPUTE W14 ROUNDED =
               FUNCTION LOG(M) * 1000000000 * 1000000000
           DISPLAY "LOG-M   =" W14
           COMPUTE W14 ROUNDED =
               FUNCTION LOG10(L) * 1000000000 * 1000000000
           DISPLAY "L10-L   =" W14
           COMPUTE W14 ROUNDED = FUNCTION ACOS(M) * 1000000000
           DISPLAY "ACOS-M  =" W14
           COMPUTE W14 ROUNDED = FUNCTION ACOS(NM)
           DISPLAY "ACOS-NM =" W14
           COMPUTE W14 ROUNDED = FUNCTION ASIN(M)
           DISPLAY "ASIN-M  =" W14
           COMPUTE W14 ROUNDED = FUNCTION ASIN(NM)
           DISPLAY "ASIN-NM =" W14
           COMPUTE W14 ROUNDED = FUNCTION SIN(ONE)
           DISPLAY "SIN-1   =" W14
           COMPUTE W14 ROUNDED = FUNCTION ANNUITY(TR 12)
           DISPLAY "ANN-T   =" W14
           EXIT PROGRAM.
       END PROGRAM PB1041EXACT8585.
