*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb125_factorial_native_size
*> rules: [RV-15.4.1-1, DOC-A.1-123]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB125 — FACTORIAL's NATIVE lane past the Int128 intermediate. ISO 15.36.3 r1 admits every
      *> nonnegative integer, so 34 is a CONFORMING argument and the old EC-ARGUMENT-FUNCTION default 0 was a
      *> silent wrong answer (zero is no 15.4.1 "approximation" of 34! = 2.95E+38). The value the 15.36.4 r1c
      *> equivalent arithmetic expression names exceeds the native Int128 intermediate (item 123's documented
      *> carrier), so the honest disposition is the SIZE ERROR condition — the same class as any intermediate
      *> the carrier cannot form (CONFORMANCE.md items 70/179): ON SIZE ERROR takes it; without checking the
      *> run unit would terminate abnormally rather than fabricate a value. 33!/31! = 33 * 32 = 1056 pins the
      *> exact lane's ceiling from below (both factorials and their quotient are Int128-exact).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB125FN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION FACTORIAL(33) / FUNCTION FACTORIAL(31)
           IF R = 1056 DISPLAY "EXACT OK" ELSE DISPLAY "EXACT BAD " R
           END-IF
           COMPUTE R = FUNCTION FACTORIAL(34)
               ON SIZE ERROR DISPLAY "SIZE OK"
               NOT ON SIZE ERROR DISPLAY "SIZE BAD " R
           END-COMPUTE
           GOBACK.
END PROGRAM PB125FN.
*>--- test
*> id: pb3953_function_argument_int128_window
*> rules: [RV-15.4.1-1, DOC-A.1-123]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3953 (docs/CONFORMANCE.md DOC-A.1-123) - an arithmetic expression used as a FUNCTION ARGUMENT is exact
      *> inside the 38-digit Int128 window and PAST it, up to the 77 digits of the exact wide intermediate a nested product
      *> keeps in a COMPUTE: the exact intrinsic family evaluates such an argument on that wide form.
      *> ISO §2023:8.8.1.3: "Native arithmetic is an implementor-defined method of evaluating an arithmetic expression, an
      *> arithmetic statement, the SUM clause, and all integer and numeric functions." (cite.py: OK 8.8.1.3), and §2023:15.4.1:
      *> "When native arithmetic is in effect, the characteristics and representation of the returned value are defined by
      *> the implementor." (cite.py: OK 15.4.1). The standard fixes no width, so CLAUDE.md rule 1 makes GnuCOBOL's behaviour
      *> the answer, and GnuCOBOL's argument temporary is arbitrary-precision: every leg below shows the EXACT value of its
      *> expression. Before the fix a 39-digit argument reached the function as its 34-digit round-to-odd image: leg 4
      *> showed ...100000, leg 5 answered 000000000, leg 6 could not tell its two arguments apart, and leg 7 stored
      *> ...0000000100000.
      *>
      *> EXPECTED VALUES, DERIVED (BIG = 10**18 - 1, K2 = 99, K3 = 999):
      *>   BIG * BIG * K2 = 98999999999999999802000000000000000099                       (38 digits - inside the window)
      *>   BIG * BIG * K3 = 998999999999999998002000000000000000999                     (39 digits - past the window)
      *>   Leg 1 ABS of the 38-digit product shows it whole.                          (ABS shows its value: DOC-A.1-92)
      *>   Leg 2 MOD (98999999999999999802000000000000000099, 1000) = 99, shown as the 9-position item a value under
      *>         2**31 has (DOC-A.1-92): 000000099.
      *>   Leg 3 BIG * BIG * K3 - (BIG * BIG * K3 - 999) is exact in a COMPUTE, 999, into S9(31): +0000000000000000000000000000999.
      *>   Leg 4 ABS of the 39-digit product (§2023:15.7.1: "The ABS function returns the absolute value of the argument.") shows all 39 digits.
      *>   Leg 5 MOD (998999999999999998002000000000000000999, 1000) (§2023:15.64.4: a - b * INTEGER (a / b)) = 999: 000000999.
      *>   Leg 6 MAX of the product and the product + 1 (§2023:15.59.4 1: the content of the argument having the greatest value) is
      *>         998999999999999998002000000000000001000 - the two share their 34-digit image, so only the exact form orders them.
      *>   Leg 7 MOVE FUNCTION INTEGER (BIG * BIG * K3) TO R: INTEGER is the product itself, and the MOVE keeps its 31 low-order
      *>         digits (§2023:14.6.8.2 4: "transferred to the receiving digits with zero fill or truncation on either end as
      *>         required"): +9999999998002000000000000000999.
      *>   Legs 8-11 (review R1-1): A = X * Y + C = 170141183460469231731687303715884105000 fits Int128 (39 digits, under
      *>         2**127 - 1 = ...884105727), so its temporary is exact; A + 1000 = ...884106000 is past Int128, on the wide
      *>         form, and its 34-digit image (...8841 then zeros) lies BELOW A. §2023:15.59.4 RV1: "The returned value is the
      *>         content of the argument-1 having the greatest value" - legs 8 and 9 MAX (A, A + 1000) = ...884106000 in
      *>         either argument order; §2023:15.63.4 RV1 ("having the least value") - leg 10 MIN = ...884105000; §2023:15.61.4 RV1 -
      *>         leg 11 MEDIAN (A + 1000, A, A + 2000), the middle of the sorted three, = ...884106000.
      *> Each leg can fail on its own: legs 1/2 if the function window moved below 38 digits, leg 3 if the arithmetic
      *> statement lost the exact wide form, legs 4-6 if a function argument past the window is lowered to its image again,
      *> leg 7 if a MOVE stores a wide function value through that image, legs 8-11 if a wide temporary is ordered
      *> against an exact narrower one by its image.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3953FA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(18) VALUE 999999999999999999.
       01 K2  PIC 99    VALUE 99.
       01 K3  PIC 999   VALUE 999.
       01 R   PIC S9(31).
       01 X   PIC 9(20) VALUE 17014118346046923173.
       01 Y   PIC 9(20) VALUE 10000000000000000000.
       01 C   PIC 9(19) VALUE 1687303715884105000.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY FUNCTION ABS (BIG * BIG * K2)
           DISPLAY FUNCTION MOD (BIG * BIG * K2, 1000)
           COMPUTE R = BIG * BIG * K3 - (BIG * BIG * K3 - 999)
           DISPLAY R
           DISPLAY FUNCTION ABS (BIG * BIG * K3)
           DISPLAY FUNCTION MOD (BIG * BIG * K3, 1000)
           DISPLAY FUNCTION MAX (BIG * BIG * K3, BIG * BIG * K3 + 1)
           MOVE FUNCTION INTEGER (BIG * BIG * K3) TO R
           DISPLAY R
           DISPLAY FUNCTION MAX (X * Y + C, X * Y + C + 1000)
           DISPLAY FUNCTION MAX (X * Y + C + 1000, X * Y + C)
           DISPLAY FUNCTION MIN (X * Y + C + 1000, X * Y + C)
           DISPLAY FUNCTION MEDIAN (X * Y + C + 1000, X * Y + C, X * Y + C + 2000)
           GOBACK.
END PROGRAM PB3953FA.
*>--- test
*> id: pb125_factorial_standard_decimal
*> rules: [RV-15.4.1-1, RV-15.4.1-L2.1]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB125 — FACTORIAL under ARITHMETIC IS STANDARD-DECIMAL. ISO 15.36.4 r1c's equivalent
      *> arithmetic expression n * (n-1) * ... * 1 evaluates on the SDIDI (8.8.1.5.2), whose 34-digit range
      *> holds 34! = 295232799039604140847618609643520000000 EXACTLY (39 digits, 7 trailing zeros — every
      *> intermediate product's dropped digits are its own trailing zeros, so no rounding ever loses a
      *> nonzero digit). The defect: the Int128-capped native lane answered for BOTH modes, so a conforming
      *> FACTORIAL(34) returned the 15.3 default 0. Hand-derived pins: 34!/33! = 34 (both exact, exact
      *> quotient); bounds 2.95E+38 < 34! < 2.96E+38; FACTORIAL(0) = 1 (r1a). A result past decimal128
      *> (FACTORIAL(9999): the product overflows near n = 1755) raises the size error condition
      *> (8.8.1.5.2 r2) — pinned through ON SIZE ERROR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB125FD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(18).
       PROCEDURE DIVISION.
       MAIN.
           IF FUNCTION FACTORIAL(34) / FUNCTION FACTORIAL(33) = 34
               DISPLAY "RATIO OK" ELSE DISPLAY "RATIO BAD" END-IF
           IF FUNCTION FACTORIAL(34) > 2.95E+38
              AND FUNCTION FACTORIAL(34) < 2.96E+38
               DISPLAY "MAG OK" ELSE DISPLAY "MAG BAD" END-IF
           IF FUNCTION FACTORIAL(0) = 1
               DISPLAY "ZERO OK" ELSE DISPLAY "ZERO BAD" END-IF
           COMPUTE R = FUNCTION FACTORIAL(9999)
               ON SIZE ERROR DISPLAY "SIZE OK"
               NOT ON SIZE ERROR DISPLAY "SIZE BAD " R
           END-COMPUTE
           GOBACK.
END PROGRAM PB125FD.
*>--- test
*> id: pb4622_float_item_function_below_2002
*> rules: [RV-15.4.1-1, RV-15.7.4-1]
*> portable: unverified
*>---
      *> kb/Work PB4622 - the refused twin of pb4622_float_item_function_value_exact. USAGE FLOAT-LONG is a COBOL-2002
      *> introduction, so below 2002 the data description is refused and no float item exists for ABS to return the
      *> content of.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4622BLW.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X5   PIC 9(5).
01 DN   USAGE FLOAT-LONG VALUE -2.5E+40.
PROCEDURE DIVISION.
    MOVE FUNCTION ABS (DN) TO X5
    STOP RUN.
END PROGRAM PB4622BLW.
*>--- test
*> id: pb4622_float_item_function_value_prohibited
*> rules: [RV-15.4.1-1, RV-15.7.4-1, GR-14.7.4.3-7]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4622 - ROUNDED MODE IS PROHIBITED asks whether the RETURNED VALUE is representable in the receiver, and the value
      *> ABS returns for a float item is the item's binary64, exactly.
      *>
      *> ISO 14.7.4.3 r7: "If the PROHIBITED phrase is specified, and the arithmetic value cannot be represented exactly in the
      *> resultant identifier, the EC-SIZE-TRUNCATION exception condition is set to exist, the size error condition exists, and the
      *> content of the resultant identifier is unchanged." A1 is FLOAT-LONG 0.1, the binary64 0.1000000000000000055511151231257827...,
      *> which PIC S9V9(19) cannot hold exactly: `COMPUTE R ROUNDED MODE IS PROHIBITED = A1` raises the size error. ABS (A1)
      *> returns the same binary64 (15.7.4 r1 a: the value of argument-1 when it is zero or positive), so it raises it too.
      *> Landed by the 17-digit shortest decimal 0.1 the value looked representable and NOT ON SIZE ERROR was taken (R stored .1).
      *> A function of an approximation only (ABS (FUNCTION EXP10 (-6))) has no exact binary value to be inexact about: its
      *> approximation is the decimal 0.000001, which S9V9(19) holds, so it is stored and NOT ON SIZE ERROR is taken.
      *>
      *> --check validated:
      *>   cite.py --check 14.7.4.3 "If the PROHIBITED phrase is specified, and the arithmetic value cannot be represented exactly in the resultant identifier" -> OK
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4622PROH.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R    PIC S9V9(19) VALUE 0.
01 ER   PIC +9.9(19).
01 A1   USAGE FLOAT-LONG VALUE 0.1.
PROCEDURE DIVISION.
    COMPUTE R ROUNDED MODE IS PROHIBITED = A1
        ON SIZE ERROR DISPLAY "P1 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "P1 STORED"
    END-COMPUTE
    COMPUTE R ROUNDED MODE IS PROHIBITED = FUNCTION ABS (A1)
        ON SIZE ERROR DISPLAY "P2 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "P2 STORED"
    END-COMPUTE
    MOVE R TO ER
    DISPLAY "P3 " ER
    COMPUTE R ROUNDED MODE IS PROHIBITED = FUNCTION ABS (FUNCTION EXP10 (-6))
        ON SIZE ERROR DISPLAY "P4 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "P4 STORED"
    END-COMPUTE
    MOVE R TO ER
    DISPLAY "P5 " ER
    GOBACK.
END PROGRAM PB4622PROH.
*>--- test
*> id: pb4622_float_item_function_value_exact
*> rules: [RV-15.4.1-1, RV-15.7.4-1, RV-15.42.4-1, RV-15.44.4-1, RV-15.49.4-1, RV-15.59.4-1, RV-15.61.4-1, RV-15.63.4-1, RV-15.77.4-1, RV-15.88.4-1, RV-15.60.4-1, RV-15.62.4-1, RV-15.76.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4622 - a value-preserving function of a FLOAT ITEM returns the item's EXACT binary value.
      *>
      *> ISO 15.59.4 r1: "The returned value is the content of the argument-1 having the greatest value." (MIN: 15.63.4 r1,
      *> "the least value"; an odd-count MEDIAN, 15.61.1: "returns the content of the argument whose value is the middle value".)
      *> 15.44.4 r1: INTEGER is "the greatest integer less than or equal to the value of argument-1". ABS (15.7.1: "returns the
      *> absolute value of the argument"), INTEGER-PART, FRACTION-PART (15.42.4 r1: "(argument-1 - FUNCTION INTEGER-PART
      *> (argument-1))"), REM (15.77.4 r1) and SUM (15.88.4 r1) have equivalent arithmetic expressions. 15.4.1 leaves the value of an
      *> equivalent expression under native arithmetic to "an implementor-defined approximation", and the implementor's
      *> determination (docs/CONFORMANCE.md, DOC-A.1-92) is that the value a function derives from a float ITEM is that item's
      *> binary64, exactly: a terminating binary fraction, which lands by its exact value as `MOVE F` and `COMPUTE R = F` land
      *> the item (14.6.8.2 r4: "transferred to the receiving digits with zero fill or truncation on either end as required").
      *> A function of an engine APPROXIMATION only (EXP10 (-6): no finite decimal spells it) stays the approximation: leg G.
      *>
      *> Items (binary64 expansions computed with exact arithmetic, not read from a compiler):
      *>   DN  = -2.5E+40  = -25000000000000000155002161260194579873792
      *>   E25 = -1.0E+25  = -10000000000000000905969664
      *>   F   = 5.9999999996 = 5.99999999959999996690385160036385059356689453125
      *>   C1  (FLOAT-SHORT) 0.1 = 0.100000001490116119384765625
      *>   A1 = 0.1 = 0.1000000000000000055511151231257827..., A2 = 0.2 = 0.2000000000000000111022302462515654...,
      *>   A3 = 0.7 = 0.6999999999999999555910790149937383...
      *> Each leg stores the function's value where the item's own store shows its digits; it can fail on its own:
      *>   A  MOVE ABS (DN) TO X5 keeps the five low integer digits of the 41-digit expansion, 73792 (as MOVE DN TO X5); a landing by
      *>      the 17-digit shortest decimal 2.5E+40 stores 00000. A2 is the same MOVE into two receivers.
      *>   B  ABS (E25) is +10000000000000000905969664; INTEGER-PART, INTEGER and MIN of the same item are -10000000000000000905969664
      *>      (the value is already an integer), where the shortest decimal gives 10000000000000000000000000.
      *>   C  FRACTION-PART (F) is F - 5 = .9999999995999999669 truncated at 19 places (the shortest decimal gives .9999999996000000000).
      *>   D  MAX (C1) and ABS (C1) are the content of C1, .1000000014901161193 (the shortest decimal of the binary32 gives ...1200).
      *>   E  the odd MEDIAN of (A1 A3 A2) is the content of A2, .2000000000000000111; MIN (A1) and MIN (A1 ONE) agree, .1000000000000000055.
      *>   F  REM (A3 A1) is A3 - A1 * 6 = .0999999999999999222 (exact binary64 value of the expression).
      *>   G  SUM (A1 A2) and MEAN (A1 A2) are the binary64 evaluation of 15.88.4 / 15.60.4 over the items, .3000000000000000444 and
      *>      .1500000000000000222, the values A1 + A2 and (A1 + A2) / 2 store; ABS (A1) + 0 is A1 + 0, and ABS (A1) + 0.5 is
      *>      A1 + 0.5, .5999999999999999777. The guard ABS (FUNCTION EXP10 (-6)) is an approximation of an approximation, 0.000001.
      *>
      *> --check validated:
      *>   cite.py --check 15.59.4 "The returned value is the content of the argument-1 having the greatest value." -> OK
      *>   cite.py --check 15.63.4 "The returned value is the content of the argument-1 having the least value." -> OK
      *>   cite.py --check 15.61.1 "returns the content of the argument whose value is the middle value" -> OK
      *>   cite.py --check 15.44.4 "The returned value is the greatest integer less than or equal to the value of argument-1." -> OK
      *>   cite.py --check 15.7.1 "The ABS function returns the absolute value of the argument." -> OK
      *>   cite.py --check 15.42.4 "(argument-1 - FUNCTION INTEGER-PART (argument-1))" -> OK
      *>   cite.py --check 15.77.4 "where argument-1 and argument-2 of the INTEGER-PART function are the same as the arguments for the REM function itself." -> OK
      *>   cite.py --check 15.88.4 "(argument-11 + argument-12)" -> OK
      *>   cite.py --check 15.4.1 "When native arithmetic is in effect and an equivalent arithmetic expression is specified, the value returned is an implementor-defined approximation of the value of that expression." -> OK
      *>   cite.py --check 14.6.8.2 "transferred to the receiving digits with zero fill or truncation on either end as required" -> OK
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4622EXACT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X5   PIC 9(5).
01 Y5   PIC 9(5).
01 R26  PIC S9(26).
01 R    PIC S9V9(19).
01 E26  PIC +9(26).
01 ER   PIC +9.9(19).
01 ONE  PIC 9 VALUE 1.
01 DN   USAGE FLOAT-LONG VALUE -2.5E+40.
01 E25  USAGE FLOAT-LONG VALUE -1.0E+25.
01 F    USAGE FLOAT-LONG VALUE 5.9999999996.
01 C1   USAGE FLOAT-SHORT VALUE 0.1.
01 A1   USAGE FLOAT-LONG VALUE 0.1.
01 A2   USAGE FLOAT-LONG VALUE 0.2.
01 A3   USAGE FLOAT-LONG VALUE 0.7.
PROCEDURE DIVISION.
    MOVE FUNCTION ABS (DN) TO X5
    DISPLAY "A1 " X5
    MOVE FUNCTION ABS (DN) TO X5 Y5
    DISPLAY "A2 " X5 " " Y5
    COMPUTE R26 = FUNCTION ABS (E25)
    MOVE R26 TO E26
    DISPLAY "B1 " E26
    COMPUTE R26 = FUNCTION INTEGER-PART (E25)
    MOVE R26 TO E26
    DISPLAY "B2 " E26
    COMPUTE R26 = FUNCTION INTEGER (E25)
    MOVE R26 TO E26
    DISPLAY "B3 " E26
    COMPUTE R26 = FUNCTION MIN (E25)
    MOVE R26 TO E26
    DISPLAY "B4 " E26
    COMPUTE R = FUNCTION FRACTION-PART (F)
    MOVE R TO ER
    DISPLAY "C1 " ER
    MOVE FUNCTION FRACTION-PART (F) TO R
    MOVE R TO ER
    DISPLAY "C2 " ER
    COMPUTE R = FUNCTION MAX (C1)
    MOVE R TO ER
    DISPLAY "D1 " ER
    COMPUTE R = FUNCTION ABS (C1)
    MOVE R TO ER
    DISPLAY "D2 " ER
    COMPUTE R = FUNCTION MEDIAN (A1 A3 A2)
    MOVE R TO ER
    DISPLAY "E1 " ER
    COMPUTE R = FUNCTION MIN (A1)
    MOVE R TO ER
    DISPLAY "E2 " ER
    COMPUTE R = FUNCTION MIN (A1 ONE)
    MOVE R TO ER
    DISPLAY "E3 " ER
    COMPUTE R = FUNCTION REM (A3 A1)
    MOVE R TO ER
    DISPLAY "F1 " ER
    COMPUTE R = FUNCTION SUM (A1 A2)
    MOVE R TO ER
    DISPLAY "G1 " ER
    COMPUTE R = FUNCTION MEAN (A1 A2)
    MOVE R TO ER
    DISPLAY "G2 " ER
    COMPUTE R = FUNCTION ABS (A1) + 0
    MOVE R TO ER
    DISPLAY "G3 " ER
    COMPUTE R = FUNCTION ABS (A1) + 0.5
    MOVE R TO ER
    DISPLAY "G4 " ER
    COMPUTE R = FUNCTION ABS (FUNCTION EXP10 (-6))
    MOVE R TO ER
    DISPLAY "G5 " ER
    GOBACK.
END PROGRAM PB4622EXACT.
*>--- test
*> id: pb4622_float_item_function_value_standard_decimal
*> rules: [RV-15.4.1-1, RV-15.7.4-1, RV-15.42.4-1, RV-15.59.4-1, RV-15.88.4-1, RV-15.60.4-1]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4622 - the STANDARD-DECIMAL twin of pb4622_float_item_function_value_exact: under ARITHMETIC IS STANDARD-DECIMAL
      *> every function equals its equivalent arithmetic expression (15.4.1 r1: "the returned value shall equal the value of the
      *> equivalent arithmetic expression") and a float item enters the standard-decimal intermediate data item through 8.8.1.5.1's
      *> conversion, rounded once to 34 digits (8.8.1.5.2 r1). The values are therefore the 34-digit images of the items' binary64
      *> expansions, and the native fix must not move them:
      *>   DN  = -25000000000000000155002161260194579873792 -> 34 digits 2500000000000000015500216126019458 then seven zeros,
      *>         so ABS (DN) stores 00000 in its five low integer digits (the native twin stores 73792).
      *>   F   = 5.99999999959999996690385160036385059356689453125 -> 5.999999999599999966903851600363851; FRACTION-PART is
      *>         .999999999599999966903851600363851, .9999999995999999669 at 19 places.
      *>   C1  = 0.100000001490116119384765625 (26 digits, exact).
      *>   A1  = 0.1000000000000000055511151231257827 (34 digits), A2 = 0.2000000000000000111022302462515654: their sum is
      *>         0.3000000000000000166533453693773481 and half of it 0.15000000000000000832667268468867405 -> .1500000000000000083.
      *>
      *> --check validated:
      *>   cite.py --check 15.4.1 "the returned value shall equal the value of the equivalent arithmetic expression" -> OK
      *>   cite.py --check 8.8.1.5.2 "If the operand value cannot be expressed exactly in an SDIDI, the value is rounded according to the rules in 11.9.11" -> OK
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4622SDEC.
OPTIONS. ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X5   PIC 9(5).
01 R26  PIC S9(26).
01 R    PIC S9V9(19).
01 E26  PIC +9(26).
01 ER   PIC +9.9(19).
01 DN   USAGE FLOAT-LONG VALUE -2.5E+40.
01 E25  USAGE FLOAT-LONG VALUE -1.0E+25.
01 F    USAGE FLOAT-LONG VALUE 5.9999999996.
01 C1   USAGE FLOAT-SHORT VALUE 0.1.
01 A1   USAGE FLOAT-LONG VALUE 0.1.
01 A2   USAGE FLOAT-LONG VALUE 0.2.
PROCEDURE DIVISION.
    MOVE FUNCTION ABS (DN) TO X5
    DISPLAY "A1 " X5
    COMPUTE R26 = FUNCTION ABS (E25)
    MOVE R26 TO E26
    DISPLAY "B1 " E26
    COMPUTE R = FUNCTION FRACTION-PART (F)
    MOVE R TO ER
    DISPLAY "C1 " ER
    COMPUTE R = FUNCTION MAX (C1)
    MOVE R TO ER
    DISPLAY "D1 " ER
    COMPUTE R = FUNCTION SUM (A1 A2)
    MOVE R TO ER
    DISPLAY "G1 " ER
    COMPUTE R = FUNCTION MEAN (A1 A2)
    MOVE R TO ER
    DISPLAY "G2 " ER
    GOBACK.
END PROGRAM PB4622SDEC.
*>--- test
*> id: pb4797_working_numerators_past_the_value_range
*> rules: [RV-15.4.1-1, RV-15.98.4-1, RV-15.74.4-1, DOC-A.1-123]
*> accept: [2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB4797 (docs/CONFORMANCE.md DOC-A.1-123): VARIANCE and PRESENT-VALUE form their value from a numerator and a denominator
*> that are not values of the program, and the numerator can pass the 10^6145 a value is held to while the value is in range.
*> ISO 15.98.4 1) VARIANCE is the mean of the squared deviations from the mean (cite.py: OK 15.98.4); 15.74.4 1) PRESENT-VALUE
*> is the sum of argument-2 over (1 + argument-1) to the k (cite.py: OK 15.74.4); 15.4.1: "the value returned is an
*> implementor-defined approximation of the value of that expression" (cite.py: OK 15.4.1).
*>
*> EXPECTED VALUES, DERIVED (Python integers): VAR  VARIANCE (0, 0, 0, 0, 0, 0, 0, 0, 0, X) with X = 2*10**3072: the mean is
*>   X/10, the variance is (X**2 - X**2/10)/10 = 0.09 X**2 = 0.36 * 10**6144 = 3.6E+6143, below 10**6145; the numerator
*>   n*sum(d**2) - (sum d)**2 = 9 X**2 = 3.6 * 10**6145 is not.
*> PV   PRESENT-VALUE (10**3100, 1, 1, 1): d = 1 + 10**3100; 1/d + 1/d**2 + 1/d**3 lies between 10**-3100 * (1 - 10**-3100) and
*>   10**-3100 * (1 + 10**-3100), so it is below 2E-3100 and above 5E-3101, while d**3 (about 10**9300) is past 10**6145.
*> (Accepted from 2014: its literals carry four-digit exponents, which §2002:8.3.1.2.2.2, item 3 refuses at 2002 - "a maximum of
*> three digits"; kb/Work PB5613.)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4797WORKING.
PROCEDURE DIVISION.
    IF FUNCTION VARIANCE (0, 0, 0, 0, 0, 0, 0, 0, 0, 2.0E+3072) = 3.6E+6143
        DISPLAY "VAR EXACT"
    ELSE
        DISPLAY "VAR WRONG"
    END-IF
    IF FUNCTION PRESENT-VALUE (1.0E+3100, 1, 1, 1) < 2.0E-3100
       AND FUNCTION PRESENT-VALUE (1.0E+3100, 1, 1, 1) > 5.0E-3101
        DISPLAY "PV IN RANGE"
    ELSE
        DISPLAY "PV WRONG"
    END-IF
    GOBACK.
END PROGRAM PB4797WORKING.
*>--- test
*> id: pb4750_exact_past_the_wide_form_variance_present_value
*> rules: [RV-15.4.1-1, RV-15.98.4-1, RV-15.86.4-1, RV-15.74.4-1, RV-15.61.4-2, DOC-A.1-123]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB4750 (docs/CONFORMANCE.md DOC-A.1-123): under NATIVE arithmetic VARIANCE, STANDARD-DEVIATION and PRESENT-VALUE
*> evaluate the function's equivalent arithmetic expression from the EXACT argument values, and so does the temporary DISPLAY
*> shows. Past the 77 digits of the 256-bit form each of them used to take the arguments as their 34-digit images (VARIANCE
*> answered 0 for 0.25, PRESENT-VALUE left the 34-digit rounding residue of its terms) and the temporary of a value past
*> that form showed its 34-digit image followed by zeros.
*> ISO 15.4.1: "When native arithmetic is in effect and an equivalent arithmetic expression is specified, the value returned is
*> an implementor-defined approximation of the value of that expression" (cite.py: OK 15.4.1). 15.98.4 1) VARIANCE is the mean of
*> the squared deviations from the mean (cite.py: OK 15.98.4). 15.86.4 1) STANDARD-DEVIATION is the square root of that
*> variance. 15.74.4 1) PRESENT-VALUE is the sum of argument-2 over (1 + argument-1) to the k (cite.py: OK 15.74.4). 15.61.4 2)
*> "When the number of occurrences of argument-1 is even, the returned value is the arithmetic mean of the two middle values"
*> (cite.py: OK 15.61.4). CLAUDE.md rule 1 sends the implementor's latitude to GnuCOBOL 3.2.0, which is exact here.
*>
*> EXPECTED VALUES, DERIVED (Python integers and fractions): BIG = 10**18 - 1, K3 = 999,
*> Q = BIG**4 * K3 * K3 = 998000999999999996007996000000000005988005999999999996007996000000000000998001 (78 digits, past the 77
*> of the wide form).
*>   VAR  VARIANCE (Q, Q + 1) = 1/4 (the mean is Q + 1/2, each deviation 1/2); the 34-digit image of Q has no unit digit.
*>   SD   STANDARD-DEVIATION (Q, Q + 1) = 1/2.
*>   PV1  PRESENT-VALUE (0.1, 11 Q, -12.1 Q + 1.21) = 11 Q / 1.1 - 12.1 Q / 1.21 + 1.21 / 1.21 = 10 Q - 10 Q + 1 = 1.
*>   PV2  a rate of 30 places, so the discount's third power has 93 digits: PRESENT-VALUE (r, A, 0, -A d d) with d = 1 + r,
*>        r = 0.500000000000000000000000000001 and A = 10**29 is A / d + 0 / d**2 - A d d / d**3 = 0.
*>   MAX  MAX (Q, 1) shows all 78 digits of Q, and ABS (Q) the same.
*>   MED  MEDIAN (Q, 1) is the mean of the two middles, (Q + 1) / 2 =
*>        499000499999999998003998000000000002994002999999999998003998000000000000499001 (Q + 1 is even), every digit.
*>   PABS ABS (PA * PA * PA) with PA = 1234567890123456789 * 10**10 (29 digits, PIC 9(20)P(10)): a wide value at a NEGATIVE scale that the 256-bit
*>        form cannot write out; the cube is 1881676372353657772490265749424677022198701224860897069000000000000000000000000000000 (85 digits, Python integer), and MAX (PA * PA * PA, 1) is the same value.
*>   PCMP the cube is 1.88E+84, larger than 1.0E+80 (an SDIDI past the 256-bit range, as is the cube's wide form at a negative scale):
*>        MAX (cube, 1.0E+80) is the cube, MIN (cube, 1.0E+80) is 10**80 (1 and 80 zeros), MEDIAN (cube, 1.0E+80, 1) is the middle
*>        value, 10**80 (review finding R2-1).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4750EXACTPAST.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 BIG PIC 9(18) VALUE 999999999999999999.
01 K3  PIC 999 VALUE 999.
01 A   PIC 9(30) VALUE 100000000000000000000000000000.
01 D   PIC 9V9(30) VALUE 1.500000000000000000000000000001.
01 PA  PIC 9(20)P(10) VALUE 12345678901234567890000000000.
01 R   PIC -(9)9.9999.
PROCEDURE DIVISION.
    COMPUTE R = FUNCTION VARIANCE (BIG * BIG * BIG * BIG * K3 * K3, BIG * BIG * BIG * BIG * K3 * K3 + 1)
    DISPLAY "VAR " R
    COMPUTE R = FUNCTION STANDARD-DEVIATION (BIG * BIG * BIG * BIG * K3 * K3, BIG * BIG * BIG * BIG * K3 * K3 + 1)
    DISPLAY "SD  " R
    COMPUTE R = FUNCTION PRESENT-VALUE (0.1, BIG * BIG * BIG * BIG * K3 * K3 * 11, 0 - BIG * BIG * BIG * BIG * K3 * K3 * 12.1 + 1.21)
    DISPLAY "PV1 " R
    COMPUTE R = FUNCTION PRESENT-VALUE (0.500000000000000000000000000001, A, 0, 0 - A * D * D)
    DISPLAY "PV2 " R
    DISPLAY "MAX " FUNCTION MAX (BIG * BIG * BIG * BIG * K3 * K3, 1)
    DISPLAY "ABS " FUNCTION ABS (BIG * BIG * BIG * BIG * K3 * K3)
    DISPLAY "MED " FUNCTION MEDIAN (BIG * BIG * BIG * BIG * K3 * K3, 1)
    DISPLAY "PABS " FUNCTION ABS (PA * PA * PA)
    DISPLAY "PMAX " FUNCTION MAX (PA * PA * PA, 1)
    DISPLAY "CMAX " FUNCTION MAX (PA * PA * PA, 1.0E+80)
    DISPLAY "CMIN " FUNCTION MIN (PA * PA * PA, 1.0E+80)
    DISPLAY "CMED " FUNCTION MEDIAN (PA * PA * PA, 1.0E+80, 1)
    GOBACK.
END PROGRAM PB4750EXACTPAST.
*>--- test
*> id: pb251_implementor_defined_argument
*> rules: [RV-15.4.1-2]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> PB251 (row RV-15.4.1-2) - an implementor-defined ARGUMENT flows into the enclosing equivalent
      *> arithmetic expression UNCHANGED, and the enclosing function's own rule then applies to it.
      *> 15.4.1 NOTE 1 item 2 makes an EAE's result implementor-defined when one or more of its ARGUMENTS are.
      *> That is a LATITUDE statement, so the only way to contradict it is to OVER-DEFINE such a result - to
      *> narrow, quantize or replace the argument's implementor-defined value on the way in. Every leg below is
      *> therefore a DETERMINISTIC consequence of the argument's own DOMAIN rule, which is exactly what an
      *> intake that preserved the value must produce and an intake that narrowed it need not.
      *>
      *> The two numeric sources of an implementor-defined VALUE (not merely an implementor-defined
      *> representation, which a COMP-2 item has and this rule is not about):
      *>   RANDOM               15.75.4 r1 - "The returned value is greater than or equal to zero and less
      *>                        than one"; r3 leaves the distinct-sequence subset to the implementor.
      *>   SECONDS-PAST-MIDNIGHT 15.80.3 r2 - the current local time expressed in seconds past midnight;
      *>                        r3 leaves the PRECISION to the implementor, and r4 admits a value >= 86400
      *>                        only under the LEAP-SECOND directive with ON, which this program does not use.
      *>
      *> IPR: INTEGER-PART is this rule's own shape - 15.49.4 r1 IS an equivalent arithmetic expression,
      *>      "(FUNCTION SIGN (argument-1) * FUNCTION INTEGER (FUNCTION ABS (argument-1)))", so NOTE 1 item 2
      *>      applies to it directly. Over [0,1) that expression is 0 for every value in the domain: SIGN is 0
      *>      or 1 and INTEGER(ABS(v)) is 0. An implementor-defined argument, a determined result.
      *> INR: 15.44.4 r1 - "the greatest integer less than or equal to the value of argument-1" - likewise 0.
      *> MXR/MNR: 15.59.4 r1 / 15.63.4 r1 are pure SELECTION ("the content of the argument-1 having the
      *>      greatest [least] value"), so the returned value IS one argument's content - the plainest form of
      *>      the propagation this rule describes - and a bound outside the domain is chosen whatever the draw.
      *> MXS/MNS: the same selection over the seconds domain [0, 86400).
      *> SPM: INTEGER-PART of the seconds value lands in [0, 86399] - the enclosing integer function neither
      *>      widened the domain nor collapsed it to a constant.
      *> ⛔ WHY THIS PAGE EXISTS. RV-15.4.1-2 was adjudicated from ONE of the renderer's argument intakes, on
      *> the stated premise that it was the only one, and the sentence that settled it - "it renders an argument
      *> WITHOUT redefining its value" - is true of RawArg and FALSE of Arg, the intake that lands an SDIDI
      *> operand at a compile-time working scale. Every intake now declares its value contract in the renderer
      *> and IntrinsicArgumentIntakeContractDriftTests holds that true; these legs are the runtime half.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB251IDARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R    PIC S9(9)V9(9).
       01 E    PIC -(9)9.9(9).
       01 S    PIC S9(9).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION INTEGER-PART(FUNCTION RANDOM).
           MOVE R TO E.
           DISPLAY "IPR=" E.
           COMPUTE R = FUNCTION INTEGER(FUNCTION RANDOM).
           MOVE R TO E.
           DISPLAY "INR=" E.
           COMPUTE R = FUNCTION MAX(FUNCTION RANDOM, 2).
           MOVE R TO E.
           DISPLAY "MXR=" E.
           COMPUTE R = FUNCTION MIN(FUNCTION RANDOM, -1).
           MOVE R TO E.
           DISPLAY "MNR=" E.
           COMPUTE R = FUNCTION MAX(FUNCTION SECONDS-PAST-MIDNIGHT, 86400).
           MOVE R TO E.
           DISPLAY "MXS=" E.
           COMPUTE R = FUNCTION MIN(FUNCTION SECONDS-PAST-MIDNIGHT, -1).
           MOVE R TO E.
           DISPLAY "MNS=" E.
           COMPUTE S = FUNCTION INTEGER-PART(FUNCTION SECONDS-PAST-MIDNIGHT).
           IF S >= 0 AND S <= 86399
               DISPLAY "SPM=OK"
           ELSE
               DISPLAY "SPM=" S
           END-IF.
           STOP RUN.
       END PROGRAM PB251IDARG.
*>--- test
*> id: pb252_mod_rem_standard_decimal
*> rules: [RV-15.4.1-L2.1]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB252 — under ARITHMETIC IS STANDARD-DECIMAL §2023:15.4.1 rule 1 leaves NO latitude: "the
      *> returned value shall equal the value of the equivalent arithmetic expression", and
      *> §2023:8.8.1.5.2 GR1 converts each argument to the SDIDI INDIVIDUALLY, so no common scale is
      *> ever formed. The native arms align first, on the Int128 carrier, and alignment multiplies —
      *> a 31-digit integer beside a scale-18 operand needs 49 digits. MOD and REM were still routed
      *> there, so this program terminated the run unit with EC-SIZE-OVERFLOW where the rule fixes an
      *> exact value.
      *>
      *> --check validated:
      *>   cite.py --check 15.4.1 "the returned value shall equal the value of the equivalent
      *>     arithmetic expression" -> OK §2023:15.4.1 1)
      *>   cite.py --check 15.77.3 "Argument-1 and argument-2 shall be of class numeric" -> OK
      *>     §2023:15.77.3 AR1  — so REM's scale-18 argument-2 below is CONFORMING source.
      *>   cite.py --check 15.64.3 "Argument-1 and argument-2 shall be integers" -> OK §2023:15.64.3 AR1
      *>     — so MOD's arguments are integers, the common scale is always 0, and MOD is here to pin
      *>     that its SDIDI routing did not change the value, not to carry a wide witness.
      *>   cite.py --check 15.49.4 "The equivalent arithmetic expression is" -> OK §2023:15.49.4 RV1
      *>     (INTEGER-PART, which §2023:15.77.4 RV1's expression invokes)
      *>   cite.py --check 8.8.1.5.2 "Any operand of an arithmetic expression that is not already in
      *>     SDIDI form is converted into this form" -> OK §2023:8.8.1.5.2 GR1   -- per OPERAND, so the
      *>     standard mode never forms the common scale the native arm aligns to.
      *>
      *> HAND-DERIVED, from §2023:15.77.4 RV1's expression a - (b * FUNCTION INTEGER-PART (a / b)):
      *>   a = 9999999999999999999999999999998, b = 1.5
      *>   a / b            = 6666666666666666666666666666665.333...
      *>   INTEGER-PART     = 6666666666666666666666666666665          (§2023:15.49.4, toward zero)
      *>   b * that         = 9999999999999999999999999999997.5
      *>   a - that         = 0.5                                       <- the required value
      *> Every intermediate above is at most 32 significant digits, so a 34-digit SDIDI holds the
      *> chain exactly (§2023:8.8.1.5.2) and the rule's value is reachable; the 49-digit ALIGNED form on
      *> the Int128 carrier is not, which is the whole point.
      *>
      *> The four MOD rows are the §2023:15.64.4 NOTE's own table, printed in the standard.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB252SD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A  PIC 9(31)   VALUE 9999999999999999999999999999998.
       01 W-B  PIC 9V9(18) VALUE 1.5.
       01 W-R  PIC 9V9(18) VALUE 0.
       01 W-M  PIC S9(4)   VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE W-R = FUNCTION REM (W-A W-B)
           IF W-R = 0.5
               DISPLAY "REM-WIDE=0.5"
           ELSE
               DISPLAY "REM-WIDE=BAD"
           END-IF
           COMPUTE W-M = FUNCTION MOD (11 5)
           IF W-M = 1
               DISPLAY "MOD-11-5=1"
           ELSE
               DISPLAY "MOD-11-5=BAD"
           END-IF
           COMPUTE W-M = FUNCTION MOD (-11 5)
           IF W-M = 4
               DISPLAY "MOD-N11-5=4"
           ELSE
               DISPLAY "MOD-N11-5=BAD"
           END-IF
           COMPUTE W-M = FUNCTION MOD (11 -5)
           IF W-M = -4
               DISPLAY "MOD-11-N5=-4"
           ELSE
               DISPLAY "MOD-11-N5=BAD"
           END-IF
           COMPUTE W-M = FUNCTION MOD (-11 -5)
           IF W-M = -1
               DISPLAY "MOD-N11-N5=-1"
           ELSE
               DISPLAY "MOD-N11-N5=BAD"
           END-IF
      *> REM's own sign rule (§2023:15.77.4 RV1 truncates toward zero, unlike MOD's floor): the same two
      *> operand pairs give -1 and 1 where MOD gives 4 and -4.
           COMPUTE W-M = FUNCTION REM (-11 5)
           IF W-M = -1
               DISPLAY "REM-N11-5=-1"
           ELSE
               DISPLAY "REM-N11-5=BAD"
           END-IF
           COMPUTE W-M = FUNCTION REM (11 -5)
           IF W-M = 1
               DISPLAY "REM-11-N5=1"
           ELSE
               DISPLAY "REM-11-N5=BAD"
           END-IF
           GOBACK.
END PROGRAM PB252SD.
*>--- test
*> id: pb62_standard_decimal_summing_family
*> rules: [RV-15.4.1-L2.1, RV-15.60.4-1, RV-15.88.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB62 (RV-15.60.4-1) - the SUMMING statistical family under ARITHMETIC IS STANDARD-DECIMAL evaluates
      *> its equivalent arithmetic expression on the SDIDI carrier, each argument converted INDIVIDUALLY. 15.4.1:
      *> under a standard mode "when an equivalent arithmetic expression is specified ... the returned value shall
      *> equal the value of the equivalent arithmetic expression"; 8.8.1.5.2 r1 converts every fixed-point operand
      *> into an SDIDI exactly (34 digits, NOTE 2). Before PB62 the native arms first ALIGNED the arguments to
      *> the list's maximum scale on the Int128 carrier - a 31-digit integer beside a scale-18 item needs 49
      *> digits - so the alignment raised a size error where the SDIDI holds every answer below exactly.
      *> MEAN  15.60.4 r1b: ((A + B) / 2) = (10^30 + 2) / 2 = 500000000000000000000000000001
      *> SUM   15.88.4:     10^30 + 2     = 1000000000000000000000000000002
      *> MIDR  15.62.4:     (max + min)/2 = 500000000000000000000000000001
      *> RANGE 15.76.4:     max - min     = 999999999999999999999999999998
      *> MEDIAN 15.61.4 r1: the middle of (2.0, 2.0, 10^30) sorted = 2.0
      *> Each receiver is pre-set to 7 so a size-error no-op cannot be misread as a value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB62SDSUMMING.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(31) VALUE 1000000000000000000000000000000.
       01 WS-B PIC 9V9(18) VALUE 2.0.
       01 R1 PIC 9(31) VALUE 7.
       01 R2 PIC 9(31) VALUE 7.
       01 R3 PIC 9(31) VALUE 7.
       01 R4 PIC 9(31) VALUE 7.
       01 R5 PIC 9(30)V9 VALUE 7.
       PROCEDURE DIVISION.
           COMPUTE R1 = FUNCTION MEAN(WS-A WS-B)
             ON SIZE ERROR DISPLAY "MEAN-SIZEERR" END-COMPUTE
           DISPLAY "MEAN=" R1
           COMPUTE R2 = FUNCTION SUM(WS-A WS-B)
             ON SIZE ERROR DISPLAY "SUM-SIZEERR" END-COMPUTE
           DISPLAY "SUM=" R2
           COMPUTE R3 = FUNCTION MIDRANGE(WS-A WS-B)
             ON SIZE ERROR DISPLAY "MIDR-SIZEERR" END-COMPUTE
           DISPLAY "MIDR=" R3
           COMPUTE R4 = FUNCTION RANGE(WS-A WS-B)
             ON SIZE ERROR DISPLAY "RANGE-SIZEERR" END-COMPUTE
           DISPLAY "RANGE=" R4
           COMPUTE R5 = FUNCTION MEDIAN(WS-A WS-B WS-B)
             ON SIZE ERROR DISPLAY "MEDIAN-SIZEERR" END-COMPUTE
           DISPLAY "MEDIAN=" R5
           GOBACK.
       END PROGRAM PB62SDSUMMING.
