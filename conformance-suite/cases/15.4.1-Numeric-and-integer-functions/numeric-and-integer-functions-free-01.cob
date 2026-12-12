*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3514_function_result_device_form
*> rules: [GR-14.9.11.4-1, RV-15.4.1-L2.2, DOC-A.1-92, DOC-A.1-56]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3514 (owner adjudication 2026-10-25, DOC-A.1-92): DISPLAY of a numeric or integer FUNCTION's returned value
      *> shows the value as the data item it is (ISO §2023:15.4: "a temporary elementary data item"), by the description that item
      *> has. §2023:15.4.1 leaves the description to the implementor under native arithmetic and §2023:14.9.11.4 GR1 leaves the DISPLAY
      *> conversion to the implementor, so the precedence of CLAUDE.md rule 1 gives both to GnuCOBOL 3.2.0, whose temporary is
      *> one of three things, and DISPLAY then shows it as DISPLAY shows any numeric item (DOC-A.1-56):
      *>
      *> 1. A COPY OF AN ARGUMENT'S ITEM, for the functions that return the CONTENT of an argument: MAX (§2023:15.59.4 RV1), MIN
      *>    (§2023:15.63.4 RV1, the FIRST of equal values in both), MEDIAN of an odd count (§2023:15.61) and MEAN of one argument
      *>    (§2023:15.60). So MAX(U1 S1) is U1's item and shows what DISPLAY U1 shows, and a literal argument is a field of the
      *>    digits written (MAX(3 -14 0 8 -3) is the literal 8; MAX(005 3) the literal 005).
      *> 2. AN UNSIGNED DISPLAY INTEGER OF FIXED WIDTH: DATE-OF-INTEGER eight digits, DAY-OF-INTEGER seven.
      *> 3. THE DESCRIPTION THE VALUE ALONE GIVES, for every other exact function: the trailing zeros of the fraction are
      *>    dropped; a value under 2**31 (2**32 unsigned) with at most 9 fraction digits is a 9-position item, one under
      *>    2**63 (2**64) with at most 18 fraction digits a 20-position item, any other exactly its own digits; the item is
      *>    signed exactly when the value is negative. So INTEGER(-12.5) is -000000013, NUMVAL("12.50") is 00000012.5,
      *>    NUMVAL("0.000000001") is .000000001 and FACTORIAL(20) is 02432902008176640000.
      *>
      *> A call the binder FOLDS to a literal shows as the literal when GnuCOBOL folds the same call (LENGTH of a fixed item:
      *> 7), and the LENGTH of a run-time-length item is a computed value (000000003). A binary64 result keeps the image a
      *> floating-point item has (PB3505): pb3514_function_result_device_form_not_copied.
      *>
      *> EXPECTED VALUES are derived from those three descriptions and the declarations, then CHECKED line by line against
      *> `cobc -x -std=default` 3.2.0 (identical except the rows of pb3514_function_result_device_form_not_copied).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3514A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U1 PIC 9(5)V99 VALUE 12.5.
       01 S1 PIC S9(5)V99 VALUE -12.5.
       01 S1P PIC S9(5)V99 VALUE 12.5.
       01 I1 PIC 9(3) VALUE 7.
       01 S2 PIC S9(3) VALUE -14.
       01 N1 PIC 9V9 VALUE 2.5.
       01 BIG PIC 9(12) VALUE 123456789012.
       01 BIG2 PIC 9(18) VALUE 123456789012345678.
       01 TX PIC X(9) VALUE " -3.75   ".
       01 CHR PIC X VALUE "A".
       01 DT PIC 9(8) VALUE 20240131.
       01 DY PIC 9(7) VALUE 2024031.
       01 INT1 PIC 9(5) VALUE 20240.
       01 ZR PIC 9(3) VALUE 0.
       01 C3 PIC S9(5)V99 COMP-3 VALUE -12.5.
       01 C3U PIC 9(5)V99 COMP-3 VALUE 12.5.
       01 B4 PIC S9(4) COMP VALUE -123.
       01 SL PIC S9(3)V99 SIGN LEADING SEPARATE VALUE -1.5.
       01 ST PIC S9(3)V99 SIGN TRAILING SEPARATE VALUE -1.5.
       01 SO PIC S9(3)V99 SIGN LEADING VALUE -1.5.
       01 N PIC 9 VALUE 3.
       01 VG.
          05 VE PIC X OCCURS 1 TO 9 DEPENDING ON N.
       PROCEDURE DIVISION.
      *> --- 1. a copy of an argument's item ---
           DISPLAY "MAX-UU=" FUNCTION MAX(U1 N1) "|"
           DISPLAY "MAX-US=" FUNCTION MAX(U1 S1) "|"
           DISPLAY "MAX-SU=" FUNCTION MAX(S1 U1) "|"
           DISPLAY "MAX-IS=" FUNCTION MAX(I1 S2) "|"
           DISPLAY "MAX-SI=" FUNCTION MAX(S2 I1) "|"
           DISPLAY "MAX-LIT=" FUNCTION MAX(3 -14 0 8 -3) "|"
           DISPLAY "MAX-LITD=" FUNCTION MAX(1.5 2.25) "|"
           DISPLAY "MAX-LIT0=" FUNCTION MAX(005 3) "|"
           DISPLAY "MAX-LITP=" FUNCTION MAX(+5 3) "|"
           DISPLAY "MAX-MIX=" FUNCTION MAX(I1 2.5) "|"
           DISPLAY "MAX-C3=" FUNCTION MAX(C3 C3U) "|"
           DISPLAY "MAX-EXPR=" FUNCTION MAX(S1 + 1 3) "|"
           DISPLAY "MAX-EXPR2=" FUNCTION MAX(S1 + 100 3) "|"
           DISPLAY "MIN-US=" FUNCTION MIN(U1 S1) "|"
           DISPLAY "MIN-IS=" FUNCTION MIN(I1 S2) "|"
           DISPLAY "MIN-LIT=" FUNCTION MIN(3 -14 0 8 -3) "|"
           DISPLAY "MIN-SIGNS=" FUNCTION MIN(SL ST SO) "|"
           DISPLAY "MIN-ST=" FUNCTION MIN(ST 5) "|"
      *> equal values: the FIRST argument's item
           DISPLAY "MAX-EQ=" FUNCTION MAX(U1 S1P) "|"
           DISPLAY "MIN-EQ=" FUNCTION MIN(S1P U1) "|"
      *> a function nested as an argument is the temporary its own function made
           DISPLAY "MAX-NEST=" FUNCTION MAX(FUNCTION INTEGER(S1) 3) "|"
           DISPLAY "MAX-NEST2=" FUNCTION MAX(FUNCTION INTEGER(S1) -20) "|"
           DISPLAY "MED1=" FUNCTION MEDIAN(ST) "|"
           DISPLAY "MED3=" FUNCTION MEDIAN(U1 S1 N1) "|"
           DISPLAY "MED5=" FUNCTION MEDIAN(SL ST SO 5 7) "|"
           DISPLAY "MEAN1=" FUNCTION MEAN(ST) "|"
      *> --- 2. an unsigned DISPLAY integer of fixed width ---
           DISPLAY "DOI=" FUNCTION DATE-OF-INTEGER(INT1) "|"
           DISPLAY "DOI0=" FUNCTION DATE-OF-INTEGER(0) "|"
           DISPLAY "DAYOI=" FUNCTION DAY-OF-INTEGER(INT1) "|"
           DISPLAY "DAYOI0=" FUNCTION DAY-OF-INTEGER(0) "|"
      *> --- 3. the description the value alone gives ---
           DISPLAY "INTEGER-S=" FUNCTION INTEGER(S1) "|"
           DISPLAY "INTEGER-U=" FUNCTION INTEGER(U1) "|"
           DISPLAY "INTEGER-BIG=" FUNCTION INTEGER(BIG2) "|"
           DISPLAY "INTPART-S=" FUNCTION INTEGER-PART(S1) "|"
           DISPLAY "SUM-I=" FUNCTION SUM(I1 S2) "|"
           DISPLAY "SUM-D=" FUNCTION SUM(U1 N1) "|"
           DISPLAY "SUM-NEG=" FUNCTION SUM(S1 S2) "|"
           DISPLAY "SUM-BIG=" FUNCTION SUM(BIG BIG2) "|"
           DISPLAY "SUM-ZERO=" FUNCTION SUM(S1P S1) "|"
           DISPLAY "MEAN=" FUNCTION MEAN(I1 S2) "|"
           DISPLAY "MEAN4=" FUNCTION MEAN(1 2 3 4) "|"
           DISPLAY "MEDIAN4=" FUNCTION MEDIAN(U1 S1 N1 I1) "|"
           DISPLAY "MIDRANGE=" FUNCTION MIDRANGE(U1 S1) "|"
           DISPLAY "RANGE=" FUNCTION RANGE(U1 S1) "|"
           DISPLAY "RANGE-I=" FUNCTION RANGE(I1 S2) "|"
           DISPLAY "MOD=" FUNCTION MOD(S2 5) "|"
           DISPLAY "REM=" FUNCTION REM(S1 5) "|"
           DISPLAY "REM2=" FUNCTION REM(U1 5) "|"
           DISPLAY "NUMVAL=" FUNCTION NUMVAL(TX) "|"
           DISPLAY "NUMVAL-L=" FUNCTION NUMVAL("12.50") "|"
           DISPLAY "NUMVAL-INT=" FUNCTION NUMVAL("42") "|"
           DISPLAY "NUMVAL-NEG=" FUNCTION NUMVAL("-42") "|"
           DISPLAY "NUMVAL-ZERO=" FUNCTION NUMVAL("0") "|"
           DISPLAY "NUMVAL-33BITS=" FUNCTION NUMVAL("4294967296") "|"
           DISPLAY "NUMVAL-NEG32=" FUNCTION NUMVAL("-2147483648") "|"
           DISPLAY "NUMVAL-S9=" FUNCTION NUMVAL("0.9999999999") "|"
           DISPLAY "NUMVAL-S9B=" FUNCTION NUMVAL("12345678.123456789") "|"
           DISPLAY "NUMVAL-S18=" FUNCTION NUMVAL("0.123456789012345678") "|"
           DISPLAY "NUMVAL-S19=" FUNCTION NUMVAL("0.1234567890123456789") "|"
           DISPLAY "NUMVAL-TINY=" FUNCTION NUMVAL("0.000000001") "|"
           DISPLAY "NUMVAL-I64=" FUNCTION NUMVAL("18446744073709551616") "|"
           DISPLAY "NUMVAL-WIDE=" FUNCTION NUMVAL("1234567890123456789012") "|"
           DISPLAY "ORD=" FUNCTION ORD(CHR) "|"
           DISPLAY "ORD-MAX=" FUNCTION ORD-MAX(U1 S1 N1) "|"
           DISPLAY "ORD-MIN=" FUNCTION ORD-MIN(U1 S1 N1) "|"
           DISPLAY "FACT=" FUNCTION FACTORIAL(5) "|"
           DISPLAY "FACT-20=" FUNCTION FACTORIAL(20) "|"
           DISPLAY "FACT-25=" FUNCTION FACTORIAL(25) "|"
           DISPLAY "FACT-0=" FUNCTION FACTORIAL(ZR) "|"
           DISPLAY "IOD=" FUNCTION INTEGER-OF-DATE(DT) "|"
           DISPLAY "IODY=" FUNCTION INTEGER-OF-DAY(DY) "|"
      *> --- the folded and the run-time LENGTH ---
           DISPLAY "LENGTH-FIXED=" FUNCTION LENGTH(U1) "|"
           DISPLAY "LENGTH-LIT=" FUNCTION LENGTH("ABC") "|"
           DISPLAY "LENGTH-VAR=" FUNCTION LENGTH(VG) "|"
           GOBACK.
END PROGRAM PB3514A.
*>--- test
*> id: pb3514_function_result_device_form_abs
*> rules: [GR-14.9.11.4-1, RV-15.4.1-L2.2, DOC-A.1-92, DOC-A.1-56]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3514 (DOC-A.1-92), the functions the 2002 and 2014 editions added to the device-form matrix of
      *> pb3514_function_result_device_form. ABS (§2023:15.7.1: "returns the absolute value of the argument") returns the argument's
      *> CONTENT magnitude in a copy of the argument's item, so the temporary has the argument's description and its sign
      *> position: ABS of a signed item shows a leading `+` (a signed item always shows its sign), ABS of an unsigned
      *> item shows none, and ABS of a negative LITERAL is a signed field of the digits written. A nested function is the
      *> temporary its own function made: ABS(INTEGER(-12.5)) copies INTEGER's SIGNED 9-position item (the value was
      *> negative when the item was made), +000000013. An arithmetic expression is a value-described temporary, signed
      *> when the expression's value is negative.
      *>
      *> SIGN is -1, 0 or 1 in a 9-position item signed only when negative; FRACTION-PART drops the trailing zeros of the
      *> fraction; HIGHEST-ALGEBRAIC / LOWEST-ALGEBRAIC are values GnuCOBOL evaluates at run time (not a fold), so the
      *> value describes the item; BYTE-LENGTH of a fixed item is a fold (7), of a run-time-length item a computed value.
      *> Every line was CHECKED against `cobc -x -std=default` 3.2.0 and is identical.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3514B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U1 PIC 9(5)V99 VALUE 12.5.
       01 S1 PIC S9(5)V99 VALUE -12.5.
       01 S2 PIC S9(3) VALUE -14.
       01 I1 PIC 9(3) VALUE 7.
       01 ZR PIC 9(3) VALUE 0.
       01 Z1 PIC S9(3) VALUE 0.
       01 C3 PIC S9(5)V99 COMP-3 VALUE -12.5.
       01 C3U PIC 9(5)V99 COMP-3 VALUE 12.5.
       01 B4 PIC S9(4) COMP VALUE -123.
       01 B5 PIC 9(9) COMP-5 VALUE 5.
       01 BD BINARY-DOUBLE SIGNED VALUE -7.
       01 SL PIC S9(3)V99 SIGN LEADING SEPARATE VALUE -1.5.
       01 ST PIC S9(3)V99 SIGN TRAILING SEPARATE VALUE -1.5.
       01 SO PIC S9(3)V99 SIGN LEADING VALUE -1.5.
       01 PP PIC 9(3)PP VALUE 1200.
       01 LP PIC PP999 VALUE 0.00123.
       01 N9 PIC S9(9) VALUE -123456789.
       01 W30 PIC S9(30) VALUE -123456789012345678901234567890.
       01 F1 COMP-1 VALUE 1.5.
       01 F2 COMP-2 VALUE 2.5.
       01 DT PIC 9(8) VALUE 20240131.
       01 DY PIC 9(7) VALUE 2024031.
       01 TX PIC X(9) VALUE " -3.75   ".
       01 TXC PIC X(12) VALUE "$1,234.50".
       01 N PIC 9 VALUE 3.
       01 VG.
          05 VE PIC X OCCURS 1 TO 9 DEPENDING ON N.
       PROCEDURE DIVISION.
           DISPLAY "ABS-S=" FUNCTION ABS(S1) "|"
           DISPLAY "ABS-U=" FUNCTION ABS(U1) "|"
           DISPLAY "ABS-I=" FUNCTION ABS(S2) "|"
           DISPLAY "ABS-Z=" FUNCTION ABS(Z1) "|"
           DISPLAY "ABS-ZR=" FUNCTION ABS(ZR) "|"
           DISPLAY "ABS-C3=" FUNCTION ABS(C3) "|"
           DISPLAY "ABS-C3U=" FUNCTION ABS(C3U) "|"
           DISPLAY "ABS-B4=" FUNCTION ABS(B4) "|"
           DISPLAY "ABS-B5=" FUNCTION ABS(B5) "|"
           DISPLAY "ABS-BD=" FUNCTION ABS(BD) "|"
           DISPLAY "ABS-SL=" FUNCTION ABS(SL) "|"
           DISPLAY "ABS-ST=" FUNCTION ABS(ST) "|"
           DISPLAY "ABS-SO=" FUNCTION ABS(SO) "|"
           DISPLAY "ABS-PP=" FUNCTION ABS(PP) "|"
           DISPLAY "ABS-LP=" FUNCTION ABS(LP) "|"
           DISPLAY "ABS-N9=" FUNCTION ABS(N9) "|"
           DISPLAY "ABS-W30=" FUNCTION ABS(W30) "|"
           DISPLAY "ABS-F1=" FUNCTION ABS(F1) "|"
           DISPLAY "ABS-F2=" FUNCTION ABS(F2) "|"
           DISPLAY "ABS-LITN=" FUNCTION ABS(-12.50) "|"
           DISPLAY "ABS-LITN0=" FUNCTION ABS(-00012.50) "|"
           DISPLAY "ABS-LITP=" FUNCTION ABS(+12.50) "|"
           DISPLAY "ABS-LITU=" FUNCTION ABS(12.50) "|"
           DISPLAY "ABS-LIT0=" FUNCTION ABS(0) "|"
           DISPLAY "ABS-EXPR=" FUNCTION ABS(S1 + 1) "|"
           DISPLAY "ABS-EXPRP=" FUNCTION ABS(U1 + 1) "|"
           DISPLAY "ABS-NEST=" FUNCTION ABS(FUNCTION ABS(S1)) "|"
           DISPLAY "ABS-NESTI=" FUNCTION ABS(FUNCTION INTEGER(S1)) "|"
           DISPLAY "ABS-NESTU=" FUNCTION ABS(FUNCTION INTEGER(U1)) "|"
           DISPLAY "MAX-NEST=" FUNCTION MAX(FUNCTION ABS(S1) 3) "|"
           DISPLAY "MAX-B=" FUNCTION MAX(B4 BD) "|"
           DISPLAY "MAX-FI=" FUNCTION MAX(F2 B5) "|"
           DISPLAY "SIGN-N=" FUNCTION SIGN(S1) "|"
           DISPLAY "SIGN-P=" FUNCTION SIGN(U1) "|"
           DISPLAY "SIGN-Z=" FUNCTION SIGN(ZR) "|"
           DISPLAY "FRAC-S=" FUNCTION FRACTION-PART(S1) "|"
           DISPLAY "FRAC-U=" FUNCTION FRACTION-PART(U1) "|"
           DISPLAY "FRAC-I=" FUNCTION FRACTION-PART(I1) "|"
           DISPLAY "FRAC-LP=" FUNCTION FRACTION-PART(LP) "|"
           DISPLAY "INT-LP=" FUNCTION INTEGER(LP) "|"
           DISPLAY "SUM-PP=" FUNCTION SUM(PP LP) "|"
           DISPLAY "NUMVAL-C=" FUNCTION NUMVAL-C(TXC) "|"
           DISPLAY "TEST-NUMVAL=" FUNCTION TEST-NUMVAL(TX) "|"
           DISPLAY "TEST-DATE=" FUNCTION TEST-DATE-YYYYMMDD(DT) "|"
           DISPLAY "TEST-DAY=" FUNCTION TEST-DAY-YYYYDDD(DY) "|"
           DISPLAY "HIGH-U=" FUNCTION HIGHEST-ALGEBRAIC(U1) "|"
           DISPLAY "LOW-S=" FUNCTION LOWEST-ALGEBRAIC(S1) "|"
           DISPLAY "LOW-U=" FUNCTION LOWEST-ALGEBRAIC(U1) "|"
           DISPLAY "HIGH-INT=" FUNCTION HIGHEST-ALGEBRAIC(ZR) "|"
           DISPLAY "LOW-COMP3=" FUNCTION LOWEST-ALGEBRAIC(C3) "|"
           DISPLAY "HIGH-COMP=" FUNCTION HIGHEST-ALGEBRAIC(B4) "|"
           DISPLAY "BYTELEN-FIXED=" FUNCTION BYTE-LENGTH(U1) "|"
           DISPLAY "BYTELEN-VAR=" FUNCTION BYTE-LENGTH(VG) "|"
           GOBACK.
END PROGRAM PB3514B.
*>--- test
*> id: pb3514_function_result_device_form_comma
*> rules: [GR-14.9.11.4-1, RV-15.4.1-L2.2, DOC-A.1-92, DOC-A.1-56]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3514 (DOC-A.1-92) under DECIMAL-POINT IS COMMA: the decimal separator of a function's device form is the
      *> program's, the comma, exactly as it is for a data item (pb3505_display_numeric_decimal_comma) and as a numeric
      *> literal is written (§2023:12.3.7.4 GR14 a: the comma is "the character written in numeric literals to represent the
      *> decimal separator"). Every description is the rule of pb3514_function_result_device_form: a copy of the argument's
      *> item (MAX, MIN, MEDIAN, a literal), or the value's own (NUMVAL, INTEGER, SUM, MEAN, REM); the comma is the only
      *> difference from that test, and the lines were CHECKED against `cobc -x -std=default` 3.2.0, which agrees.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3514C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U1 PIC 9(5)V99 VALUE 12,5.
       01 S1 PIC S9(5)V99 VALUE -12,5.
       01 X PIC 9V99 VALUE 1,5.
       01 Y PIC 9V99 VALUE 2,25.
       01 V PIC V9(3) VALUE ,5.
       PROCEDURE DIVISION.
           DISPLAY "MAX-ITEM=" FUNCTION MAX(X Y) "|"
           DISPLAY "MAX-US=" FUNCTION MAX(U1 S1) "|"
           DISPLAY "MIN-US=" FUNCTION MIN(U1 S1) "|"
           DISPLAY "MAX-LIT=" FUNCTION MAX(1,5 2,25) "|"
           DISPLAY "MIN-V=" FUNCTION MIN(V 1) "|"
           DISPLAY "SUM=" FUNCTION SUM(X Y) "|"
           DISPLAY "SUM-NEG=" FUNCTION SUM(S1 X) "|"
           DISPLAY "MEAN=" FUNCTION MEAN(X Y) "|"
           DISPLAY "INTEGER=" FUNCTION INTEGER(S1) "|"
           DISPLAY "NUMVAL=" FUNCTION NUMVAL("-1,5") "|"
           DISPLAY "NUMVAL-TINY=" FUNCTION NUMVAL("0,000000001") "|"
           DISPLAY "REM=" FUNCTION REM(S1 5) "|"
           DISPLAY "MEDIAN=" FUNCTION MEDIAN(U1 S1 X Y) "|"
           GOBACK.
END PROGRAM PB3514C.
*>--- test
*> id: pb3514_function_result_device_form_folded_wide
*> rules: [GR-14.9.11.4-1, RV-15.4.1-L2.2, DOC-A.1-92, DOC-A.1-56]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3514 review round 1 (DOC-A.1-92). Two consequences of one rule: a function's returned value is a temporary
      *> data item (§2023:15.4) and DISPLAY shows the temporary by the description the implementor gave it (§2023:14.9.11.4 GR1).
      *> (1) A call the compiler folds to a literal that GnuCOBOL 3.2.0 does NOT fold (HIGHEST-/LOWEST-ALGEBRAIC) is still a
      *>     function's returned value, so as the argument of ABS, MAX, MIN, MEDIAN or MEAN its temporary is described by its
      *>     value, exactly as it is when DISPLAY shows the call itself (000000999).
      *> (2) ABS of a NEGATIVE arithmetic expression is a signed temporary holding the magnitude (+), however many digits the
      *>     expression has: 37 digits and 39 digits both show the sign (the runtime keeps a description for a value past the
      *>     38 digits an Int128 holds). cobc shows both with a leading zero (a GMP size estimate that exceeds the true digit
      *>     count by one), which this compiler does not copy (pb3514_function_result_device_form_not_copied), so those two
      *>     lines are derived from the rule, the other eight are identical to cobc.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3514F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC S999 VALUE -5.
       01 U PIC 999 VALUE 5.
       01 BIG PIC S9(18) VALUE -999999999999999999.
       PROCEDURE DIVISION.
           DISPLAY "HIGH=" FUNCTION HIGHEST-ALGEBRAIC(S) "|"
           DISPLAY "LOW=" FUNCTION LOWEST-ALGEBRAIC(S) "|"
           DISPLAY "ABS-HIGH=" FUNCTION ABS(FUNCTION HIGHEST-ALGEBRAIC(S)) "|"
           DISPLAY "ABS-LOW=" FUNCTION ABS(FUNCTION LOWEST-ALGEBRAIC(S)) "|"
           DISPLAY "MAX-HIGH=" FUNCTION MAX(FUNCTION HIGHEST-ALGEBRAIC(U) 1) "|"
           DISPLAY "MIN-LOW=" FUNCTION MIN(FUNCTION LOWEST-ALGEBRAIC(S) 0) "|"
           DISPLAY "MEAN-HIGH=" FUNCTION MEAN(FUNCTION HIGHEST-ALGEBRAIC(S)) "|"
           DISPLAY "MEDIAN-HIGH=" FUNCTION MEDIAN(FUNCTION HIGHEST-ALGEBRAIC(S) 1 2) "|"
           DISPLAY "ABS-37=" FUNCTION ABS(BIG * 10000000000000000000) "|"
           DISPLAY "ABS-39=" FUNCTION ABS(BIG * 1000000000000000000000) "|"
           GOBACK.
END PROGRAM PB3514F.
*>--- test
*> id: pb3514_function_result_device_form_not_copied
*> rules: [GR-14.9.11.4-1, RV-15.4.1-L2.2, DOC-A.1-92, DOC-A.1-56]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB3514 (DOC-A.1-92): where WiseOwl COBOL's device form of a function's returned value DIFFERS from GnuCOBOL
      *> 3.2.0's, on purpose, and why. ISO leaves the description of the returned-value item to the implementor (§2023:15.4.1), so
      *> the precedence of CLAUDE.md rule 1 follows GnuCOBOL only where GnuCOBOL's form is a DESCRIPTION. Each row here is a
      *> place where it shows a figure the value does not have or an image no description gives; expected values are derived
      *> from the determination, not copied from a run of cobc.
      *>
      *> 1. NO DIGIT IS CUT. GnuCOBOL's 4-byte temporary has 9 digit positions, so a 10-digit value (2147483647, 4294967295)
      *>    shows without its high-order digit (147483647, 294967295). The positions here are max(9, the value's digits).
      *> 2. NO DIGIT IS INVENTED. GnuCOBOL's DISPLAY temporary takes its digit count from GMP's size ESTIMATE, which exceeds
      *>    the true count by one for some values from 2**64 on and shows a leading zero (-09223372036854775808,
      *>    0999999999999999999999). The digit count here is the value's own.
      *> 3. A BINARY64 RESULT KEEPS THE IMAGE A FLOATING-POINT ITEM HAS (kb/Work PB3505 declined GnuCOBOL's float image): the
      *>    shortest round-trip text. SQRT, EXP, PI and the trigonometric family return binary64 under native arithmetic
      *>    (§2023:15.4.1), and a function given a floating-point item (COMP-1 / COMP-2) returns binary64 too. GnuCOBOL shows
      *>    SQRT(4) as 000000002, SQRT(2) with 100 digits, and ABS of a COMP-2 holding -0.1 as 0.09999999999999999.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3514E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F1 COMP-1 VALUE 1.5.
       01 F2 COMP-2 VALUE 2.5.
       01 F3 COMP-2 VALUE -0.1.
       PROCEDURE DIVISION.
      *> 1.
           DISPLAY "TEN-DIGITS=" FUNCTION NUMVAL("2147483647") "|"
           DISPLAY "TEN-DIGITS-U=" FUNCTION NUMVAL("4294967295") "|"
           DISPLAY "TEN-DIGITS-N=" FUNCTION NUMVAL("-2147483647") "|"
      *> 2.
           DISPLAY "I63=" FUNCTION NUMVAL("-9223372036854775808") "|"
           DISPLAY "I63B=" FUNCTION NUMVAL("-9223372036854775809") "|"
           DISPLAY "I70=" FUNCTION NUMVAL("999999999999999999999") "|"
           DISPLAY "I70N=" FUNCTION NUMVAL("-99999999999999999999") "|"
      *> 3.
           DISPLAY "SQRT4=" FUNCTION SQRT(4) "|"
           DISPLAY "SQRT2=" FUNCTION SQRT(2) "|"
           DISPLAY "EXP0=" FUNCTION EXP(0) "|"
           DISPLAY "SIN0=" FUNCTION SIN(0) "|"
           DISPLAY "COS0=" FUNCTION COS(0) "|"
           DISPLAY "SUM-F=" FUNCTION SUM(F2 F1) "|"
           DISPLAY "INTEGER-F=" FUNCTION INTEGER(F2) "|"
           DISPLAY "ABS-F3=" FUNCTION ABS(F3) "|"
           DISPLAY "MAX-F=" FUNCTION MAX(F1 F2) "|"
           GOBACK.
END PROGRAM PB3514E.
*>--- test
*> id: pb3514_function_result_device_form_standard_decimal
*> rules: [GR-14.9.11.4-1, RV-15.4.1-L2.2, DOC-A.1-92, DOC-A.1-56]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB3514 (DOC-A.1-92) under ARITHMETIC IS STANDARD-DECIMAL (§2023:8.8.1.5; §2023:15.4.1: "the returned value for numeric
      *> and integer functions is contained in a temporary standard data item in the intermediate form defined for the
      *> arithmetic mode in effect"). A function the native mode answers in binary64 (SQRT, EXP, PI) answers on the SDIDI
      *> here, an exact decimal value, so the value alone describes its temporary exactly as for every other exact function
      *> (pb3514_function_result_device_form): SQRT(4) is 2 in a 9-position item, EXP(0) is 1, SQRT(2) and PI are DISPLAY
      *> items of their 34 significant digits (the SDIDI's decimal128 precision, §2023:8.8.1.5.2). The selection functions copy
      *> an argument's item in every mode. Expected values are derived from the SDIDI values and the description rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3514D.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U1 PIC 9(5)V99 VALUE 12.5.
       01 S1 PIC S9(5)V99 VALUE -12.5.
       01 X PIC 9V99 VALUE 1.5.
       PROCEDURE DIVISION.
           DISPLAY "SQRT4=" FUNCTION SQRT(4) "|"
           DISPLAY "SQRT2=" FUNCTION SQRT(2) "|"
           DISPLAY "EXP0=" FUNCTION EXP(0) "|"
           DISPLAY "PI=" FUNCTION PI "|"
           DISPLAY "MAX-US=" FUNCTION MAX(U1 S1) "|"
           DISPLAY "ABS-S=" FUNCTION ABS(S1) "|"
           DISPLAY "MIN-US=" FUNCTION MIN(U1 S1) "|"
           DISPLAY "SUM=" FUNCTION SUM(U1 X) "|"
           DISPLAY "INTEGER=" FUNCTION INTEGER(S1) "|"
           DISPLAY "NUMVAL=" FUNCTION NUMVAL("12.50") "|"
           DISPLAY "MEAN=" FUNCTION MEAN(1 2 3) "|"
           DISPLAY "ORD-MAX=" FUNCTION ORD-MAX(U1 S1 X) "|"
           GOBACK.
END PROGRAM PB3514D.
*>--- test
*> id: pb4635_parenthesized_argument_description
*> rules: [GR-14.9.11.4-1, RV-15.4.1-L2.2, DOC-A.1-92, DOC-A.1-56]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4635 review R2-2 (DOC-A.1-92). The selecting functions (ABS, MAX, MIN, MEDIAN, MEAN) return a copy of the
      *> argument they select, and the description of that temporary is implementor-defined (§2023:15.4.1: "the characteristics
      *> and representation of the returned value are defined by the implementor"; §2023:14.9.11.4 GR1), which CLAUDE.md rule 1 and
      *> DOC-A.1-92 give to GnuCOBOL 3.2.0. Its parser makes a parenthesized sole item or literal the identifier or literal
      *> it encloses, so the temporary is the item's: ABS((I3)) shows what ABS(I3) shows. This compiler binds (I3) as the
      *> arithmetic expression it is (§2023:8.8.1.1; it is refused where a data item is required, pb4635-findstr-parenthesized-item),
      *> and the image of the returned value must not follow: an expression such as I3 + 0 is a value-described temporary
      *> (000000003), which GnuCOBOL's identifier is not.
      *>
      *> Each parenthesized line is paired with its bare spelling, and the two print the same. The bare images are the ones
      *> pb3514_function_result_device_form_abs records as CHECKED against `cobc -x -std=default` 3.2.0: an unsigned PIC 9
      *> shows its one digit, a signed PIC S99 its sign and two digits, a literal its digits, and MAX / MIN / MEDIAN / MEAN of
      *> one selected argument copy that argument. The last line is the control for the distinction: a genuine expression keeps
      *> the value-described image.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4635DESC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I2 PIC 9 VALUE 2.
       01 I3 PIC S99 VALUE -3.
       01 F2 PIC 9V9 VALUE 2.5.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "ABS-I2=" FUNCTION ABS(I2) "|" FUNCTION ABS((I2)) "|"
           DISPLAY "ABS-I3=" FUNCTION ABS(I3) "|" FUNCTION ABS((I3)) "|"
           DISPLAY "ABS-LIT=" FUNCTION ABS(3) "|" FUNCTION ABS((3)) "|"
           DISPLAY "ABS-F2=" FUNCTION ABS(F2) "|" FUNCTION ABS((F2)) "|"
           DISPLAY "MAX-I2=" FUNCTION MAX(I2 1) "|" FUNCTION MAX((I2) 1) "|"
           DISPLAY "MAX-F2=" FUNCTION MAX(F2 1) "|" FUNCTION MAX((F2) 1) "|"
           DISPLAY "MIN-I2=" FUNCTION MIN(I2 5) "|" FUNCTION MIN((I2) 5) "|"
           DISPLAY "MEDIAN-I2=" FUNCTION MEDIAN(I2) "|" FUNCTION MEDIAN((I2)) "|"
           DISPLAY "MEAN-I2=" FUNCTION MEAN(I2) "|" FUNCTION MEAN((I2)) "|"
           DISPLAY "EXPR-I2=" FUNCTION ABS(I2 + 0) "|"
           GOBACK.
       END PROGRAM PB4635DESC.
*>--- test
*> id: pb4124_held_function_argument_below_2002
*> rules: [GR-8.4.3.2.4-2, RV-15.4.1-1]
*> portable: unverified
*>---
      *> kb/Work PB4124 - the negative of pb4124_held_function_argument_keeps_description. The user-defined function whose
      *> activation holds the argument to its left is a COBOL-2002 introduction (the FUNCTION-ID paragraph, ISO 11.5), so
      *> the program is refused by name at 85 - COBOL0900, the introduction gate.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB4124N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(8).
       01 L-R PIC 9(8).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           MOVE L-X TO L-R.
           GOBACK.
       END FUNCTION PB4124N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4124B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(4) VALUE 7.
       01 WS-B PIC 9(4) VALUE 3.
       01 WS-LO PIC 9(8) VALUE 0.
       01 WS-N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION LENGTH (FUNCTION MAX (WS-A * WS-B, FUNCTION PB4124N (WS-LO))) TO WS-N
           STOP RUN.
       END PROGRAM PB4124B.
*>--- test
*> id: pb4124_held_function_argument_keeps_description
*> rules: [GR-8.4.3.2.4-2, RV-15.4.1-1, DOC-A.1-92]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4124 - ISO §2023:8.4.3.2.4 GR2: "At the time reference is made to a function, its arguments are evaluated
      *> individually in the order specified in the list of arguments, from left to right." (cite.py: OK 8.4.3.2.4 2)).
      *> GR2 orders the evaluation and nothing else, so an earlier argument that a LATER argument's user-defined function
      *> activation could change is evaluated first and HELD, and the call's result is the result it would have had
      *> without the activation: §2023:15.4.1's "the returned value is the same for all instances of a given function ... so long
      *> as the value and order of the arguments ... are unchanged" (cite.py: OK 15.4.1), and §2023:15.4: "The evaluation of a
      *> function produces a returned value in a temporary elementary data item" (cite.py: OK 15.4). The temporary's
      *> description is implementor-defined under native arithmetic (§2023:15.4.1; docs/CONFORMANCE.md DOC-A.1-92 gives
      *> GnuCOBOL 3.2.0's: MAX, MIN and MEDIAN return a COPY of the selected argument's item, an arithmetic expression is
      *> described by its value), so no length is asserted here; what is asserted is that holding an argument changes
      *> NEITHER the item the selection returns NOR its length. FUNCTION LENGTH answers "the length of argument-1 in
      *> alphanumeric character positions" (§2023:15.50.4 RV3, cite.py: OK 15.50.4 3)) and FUNCTION BYTE-LENGTH "the length of
      *> argument-1 in number of bytes" (§2023:15.14.4 RV1, cite.py: OK 15.14.4 1)), of the temporary a function-identifier
      *> references (§2023:8.4.3.2.4 GR1), so each pair below measures the SAME call twice, once with a literal filler argument
      *> (nothing to hold) and once with a user-defined function activation as the filler (the argument to its left is held).
      *> The filler never wins the selection, so both calls select the same argument, whose item is the item measured.
      *> Before the fix the held argument was described by the intermediate item it was held in: the pair EXPR measured 4
      *> and 8, NEST measured 8 and 38, NESTLIT 1 and 38 (the nested MAX selected the literal 5).
      *>   EXPR   - an arithmetic expression argument: LENGTH.
      *>   NEST   - a nested MAX that selects the data item WS-C (PIC 9(8)): LENGTH and BYTE-LENGTH.
      *>   NESTLIT- a nested MAX that selects the literal 5: LENGTH.
      *>   MIN    - a nested MIN over an expression and an item, under a MIN: BYTE-LENGTH.
      *>   MEDIAN - MEDIAN, an odd count, selects the middle argument WS-C: LENGTH.
      *>   ORDER  - GR2 itself: MIN (MAX (WS-O, 1), activation that adds 1 to WS-O) - the nested MAX is evaluated BEFORE the
      *>            activation, 4, so the minimum of 4 and 99999999 is 4 (read after it, 5).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB4124F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-O PIC 9(4) EXTERNAL.
       LINKAGE SECTION.
       01 L-X PIC 9(8).
       01 L-R PIC 9(8).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           ADD 1 TO WS-O.
           MOVE L-X TO L-R.
           GOBACK.
       END FUNCTION PB4124F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4124.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB4124F
           FUNCTION MAX INTRINSIC
           FUNCTION MIN INTRINSIC
           FUNCTION MEDIAN INTRINSIC
           FUNCTION LENGTH INTRINSIC
           FUNCTION BYTE-LENGTH INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-O  PIC 9(4) EXTERNAL.
       01 WS-A  PIC 9(4) VALUE 7.
       01 WS-B  PIC 9(4) VALUE 3.
       01 WS-C  PIC 9(8) VALUE 21.
       01 WS-Z  PIC 9(4) VALUE 0.
       01 WS-LO PIC 9(8) VALUE 0.
       01 WS-HI PIC 9(8) VALUE 99999999.
       01 WS-U  PIC 9(4).
       01 WS-F  PIC 9(4).
       01 WS-R  PIC 9(8).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION LENGTH (FUNCTION MAX (WS-A * WS-B, 0)) TO WS-U
           MOVE FUNCTION LENGTH (FUNCTION MAX (WS-A * WS-B, FUNCTION PB4124F (WS-LO))) TO WS-F
           PERFORM REPORT-PAIR-EXPR
           MOVE FUNCTION LENGTH (FUNCTION MAX (FUNCTION MAX (WS-C, 5), 0)) TO WS-U
           MOVE FUNCTION LENGTH (FUNCTION MAX (FUNCTION MAX (WS-C, 5), FUNCTION PB4124F (WS-LO))) TO WS-F
           PERFORM REPORT-PAIR-NEST-LENGTH
           MOVE FUNCTION BYTE-LENGTH (FUNCTION MAX (FUNCTION MAX (WS-C, 5), 0)) TO WS-U
           MOVE FUNCTION BYTE-LENGTH (FUNCTION MAX (FUNCTION MAX (WS-C, 5), FUNCTION PB4124F (WS-LO))) TO WS-F
           PERFORM REPORT-PAIR-NEST-BYTES
           MOVE FUNCTION LENGTH (FUNCTION MAX (FUNCTION MAX (WS-Z, 5), 0)) TO WS-U
           MOVE FUNCTION LENGTH (FUNCTION MAX (FUNCTION MAX (WS-Z, 5), FUNCTION PB4124F (WS-LO))) TO WS-F
           PERFORM REPORT-PAIR-NESTLIT
           MOVE FUNCTION BYTE-LENGTH (FUNCTION MIN (FUNCTION MIN (WS-C, WS-A * WS-B), 99999999)) TO WS-U
           MOVE FUNCTION BYTE-LENGTH (FUNCTION MIN (FUNCTION MIN (WS-C, WS-A * WS-B), FUNCTION PB4124F (WS-HI))) TO WS-F
           PERFORM REPORT-PAIR-MIN
           MOVE FUNCTION LENGTH (FUNCTION MEDIAN (WS-C, 0, 99999999)) TO WS-U
           MOVE FUNCTION LENGTH (FUNCTION MEDIAN (WS-C, 0, FUNCTION PB4124F (WS-HI))) TO WS-F
           PERFORM REPORT-PAIR-MEDIAN
           MOVE 4 TO WS-O
           COMPUTE WS-R = FUNCTION MIN (FUNCTION MAX (WS-O, 1), FUNCTION PB4124F (WS-HI))
           DISPLAY "ORDER=" WS-R " O=" WS-O
           GOBACK.
       REPORT-PAIR-EXPR.
           IF WS-U = WS-F DISPLAY "EXPR LENGTH SAME" ELSE DISPLAY "EXPR LENGTH DIFFERENT" END-IF.
       REPORT-PAIR-NEST-LENGTH.
           IF WS-U = WS-F DISPLAY "NEST LENGTH SAME" ELSE DISPLAY "NEST LENGTH DIFFERENT" END-IF.
       REPORT-PAIR-NEST-BYTES.
           IF WS-U = WS-F DISPLAY "NEST BYTES SAME" ELSE DISPLAY "NEST BYTES DIFFERENT" END-IF.
       REPORT-PAIR-NESTLIT.
           IF WS-U = WS-F DISPLAY "NESTLIT LENGTH SAME" ELSE DISPLAY "NESTLIT LENGTH DIFFERENT" END-IF.
       REPORT-PAIR-MIN.
           IF WS-U = WS-F DISPLAY "MIN BYTES SAME" ELSE DISPLAY "MIN BYTES DIFFERENT" END-IF.
       REPORT-PAIR-MEDIAN.
           IF WS-U = WS-F DISPLAY "MEDIAN LENGTH SAME" ELSE DISPLAY "MEDIAN LENGTH DIFFERENT" END-IF.
       END PROGRAM PB4124.
*>--- test
*> id: pb13_float_quantize_headroom
*> rules: [RV-15.4.1-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB13 - the float->fixed quantizer's saturation is REACHABLE and SILENT (FIXED; enabled). This pins the
      *> CORRECT behaviour; it was drafted before the fix so the repro was executable and
      *> spec-derived the moment the fix lands, rather than living only in a prose ledger.
      *>
      *> IntrinsicRenderer#RenderFloat quantizes through CobolIntrinsics#FromDouble at ws = max(Receiver.Scale, 9),
      *> and FromDouble saturates at |scaled| >= 1.7e38. At ws = 9 the intermediate needs
      *> (receiver integer digits + 9) decimal digits and Int128 supplies only ~38, so a 31-digit receiver is two
      *> digits short. PB5 fixed one instance and recorded the clamp as "unreachable from a declarable receiver";
      *> that premise is false twice - PictureAnalyzer caps digits at 31 (CA33), so PIC 9(31) is legal, and the
      *> clamp fires at the FUNCTION's quantization point, before any store, so it needs no receiver at all.
      *>
      *> CASE 1 - 15.34.4 r1 makes the equivalent arithmetic expression (FUNCTION E ** argument-1) and 15.4.1
      *> permits an implementor-defined APPROXIMATION of it under native arithmetic. e**70 = 2.5154386709191670E30
      *> fits a 31-digit receiver, so 14.7.4 raises nothing and the receiver must hold that approximation.
      *> Int128.MaxValue/10**9 is not an approximation of it - it is wrong by a factor of about fifteen.
      *>
      *> CASE 2 - the receiver-free half, and the sharper one. A relation operand renders under
      *> ReceiverContext.None (scale 0, so ws = 9), so BOTH sides saturate to the same Int128.MaxValue and two
      *> values a FACTOR OF TEN apart compare EQUAL. 15.35.4 r1 gives EXP10 the equivalent expression
      *> (10 ** argument-1), so 10**30 and 10**31 are distinct values and the relation is FALSE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB13QUANT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(31).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION EXP(70)
               ON SIZE ERROR DISPLAY "SIZE-ERROR"
               NOT ON SIZE ERROR DISPLAY "NO-SIZE-ERROR"
           END-COMPUTE
      *> The leading digits of e**70; the tail is 15.4.1 approximation latitude, so only the magnitude and the
      *> leading digits are asserted - a saturated result differs in the FIRST digit, which is what this catches.
           IF R > 2515438670000000000000000000000
              AND R < 2515438680000000000000000000000
              DISPLAY "EXP70=IN-RANGE"
           ELSE
              DISPLAY "EXP70=WRONG"
           END-IF
           IF FUNCTION EXP10(30) = FUNCTION EXP10(31)
              DISPLAY "EXP10-DISTINCT=NO"
           ELSE
              DISPLAY "EXP10-DISTINCT=YES"
           END-IF
           GOBACK.
END PROGRAM PB13QUANT.
*>--- test
*> id: pb3953_function_argument_below_2002
*> rules: [RV-15.4.1-1]
*> portable: unverified
*>---
      *> kb/Work PB3953, PB4296 - the negative of pb3953_function_argument_int128_window. FUNCTION ABS is an ISO/IEC 1989:2002
      *> introduction (Annex F.2 item 78 of that edition lists it among the new intrinsic functions; tests/version-matrix/
      *> intrinsic-introductions.json), so the program is refused by name below 2002 - COBOL1502, the D8 catalog window - at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3953FB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(18) VALUE 999999999999999999.
       01 K2  PIC 99    VALUE 99.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY FUNCTION ABS (BIG * BIG * K2)
           STOP RUN.
*>--- test
*> id: pb620_combined_datetime_eae
*> rules: [RV-15.4.1-1, AR-15.17.3-2, RV-15.17.4-1]
*> accept: [2014]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB620 — ISO §2023:15.17 COMBINED-DATETIME under a STANDARD arithmetic mode: the function EQUALS
      *> its own equivalent arithmetic expression whatever CARRIER argument-2 arrives on.
      *>
      *> THE RULE. §2023:15.17.4 RV1: "The equivalent arithmetic expression is as follows:" argument-1 +
      *> (argument-2 / 100000). §2023:15.4.1, for a standard mode: "the returned value shall equal the value of
      *> the equivalent arithmetic expression", and its NOTE 2 states the consequence outright — the relation
      *> condition `function-identifier = equivalent-arithmetic-expression` "will evaluate to true". The
      *> argument's own rule places NO fraction-digit limit on it: §2023:15.17.3 AR2 says only "Argument-2 shall be
      *> in standard numeric time form", and §2023:15.5.5 defines that form by MAGNITUDE alone — "a numeric value
      *> representing seconds past midnight", >= 0 and < 86,400 (< 86,401 under >>LEAP-SECOND ON).
      *>
      *> THE DEFECT. COMBINED-DATETIME was the one §2023:15.4.1 r1 function still consuming its argument through
      *> the LANDING intake, which truncates an SDIDI operand at max(receiver scale, 6). A plain data-item
      *> argument is not on that carrier and was always exact; a §2023:15.3 type-10 ARITHMETIC EXPRESSION is, and
      *> in a receiver-less context — a relation condition, a DISPLAY — it lost every digit past the sixth.
      *> Measured before the fix: the EQ leg below printed BAD, and DISPLAY of the same reference printed
      *> 1.03661123456 against the 1.0366112345678 its literal-argument twin printed in the same program.
      *>
      *> THE EXPECTED VALUES are computed from the rule, not observed: 3661.12345678 / 100000 =
      *> 0.0366112345678 exactly (a division by a power of ten is a decimal point shift, so it is exact on
      *> both carriers at every argument scale), + 1 = 1.0366112345678, which a PIC 9V9(13) receiver holds
      *> with no truncation at all. A and B are one value reaching one receiver over the two
      *> carriers; C is the equivalent arithmetic expression spelled out by hand.
      *>
      *> ARMED, NOT ASSUMED. G1/G2 are the §2023:15.17.3 AR2 screen, asked of both carriers: 86400 seconds is
      *> outside standard numeric time form under the implied >>LEAP-SECOND OFF (§2023:7.3.17.4 GR5, "greater than
      *> or equal to zero and less than 86,400"), so §2023:15.3 sets EC-ARGUMENT-FUNCTION, the declarative reports
      *> it, and the abandoned COMPUTE leaves the receiver at its preset. Both carriers ask ONE screen, so a
      *> guard that drifted between them would show here as one ARMED line instead of two.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB620CDT.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S   PIC 9(5)V9(8) VALUE 3661.12345678.
       01 WS-BAD PIC 9(5)V9(8) VALUE 86400.
       01 WS-A   PIC 9V9(13).
       01 WS-B   PIC 9V9(13).
       01 WS-C   PIC 9V9(13).
       01 ES     PIC X(20).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ES
           DISPLAY "ARMED=" ES.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
      *> A — the EXACT carrier: a plain data item, at its own scale.
           COMPUTE WS-A = FUNCTION COMBINED-DATETIME(1, WS-S)
           DISPLAY "A=" WS-A
      *> B — the SDIDI carrier: the same VALUE through a §2023:15.3 type-10 arithmetic expression.
           COMPUTE WS-B = FUNCTION COMBINED-DATETIME(1, WS-S + 0)
           DISPLAY "B=" WS-B
      *> C — §2023:15.17.4 RV1's equivalent arithmetic expression, written out.
           COMPUTE WS-C = 1 + ((WS-S + 0) / 100000)
           DISPLAY "C=" WS-C
      *> EQ — §2023:15.4.1 NOTE 2's relation condition, in a receiver-less context: the leg the landing broke.
           IF FUNCTION COMBINED-DATETIME(1, WS-S + 0) = 1 + ((WS-S + 0) / 100000)
               DISPLAY "EQ=OK"
           ELSE
               DISPLAY "EQ=BAD"
           END-IF
      *> AGREE — §2023:15.4.1 requires the returned value to be "the same for all instances of a given
      *> function ... so long as the value and order of the arguments ... are unchanged". The CARRIER an
      *> argument arrives on is not part of that proviso, so the two references are one value.
           IF FUNCTION COMBINED-DATETIME(1, WS-S) =
              FUNCTION COMBINED-DATETIME(1, WS-S + 0)
               DISPLAY "AGREE=OK"
           ELSE
               DISPLAY "AGREE=BAD"
           END-IF
      *> G1/G2 — the §2023:15.17.3 AR2 screen from each carrier in turn.
           MOVE 9 TO WS-A
           COMPUTE WS-A = FUNCTION COMBINED-DATETIME(1, WS-BAD)
           DISPLAY "G1=" WS-A
           MOVE 9 TO WS-B
           COMPUTE WS-B = FUNCTION COMBINED-DATETIME(1, WS-BAD + 0)
           DISPLAY "G2=" WS-B
           STOP RUN.
       END PROGRAM PB620CDT.
