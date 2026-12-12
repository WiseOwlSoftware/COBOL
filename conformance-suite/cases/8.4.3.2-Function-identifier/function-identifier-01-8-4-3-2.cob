      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5163_empty_argument_list_2002
      *> rules: [FMT-8.4.3.2.2, SR-8.4.3.2.3-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5163: an empty argument list after the word FUNCTION
      *> and a function name is a COBOL-2002 form. ISO/IEC 1989:2002
      *> 8.4.2.2.1 brackets the argument inside the parentheses, and the
      *> NOTE of its 8.4.2.2.2 SR4 writes "FUNCTION MAX (FUNCTION RANDOM
      *> () A B)"; the 1985 format (IV.4.3.8.3.2) writes the parentheses
      *> only around one or more arguments (the refusal at 85 is
      *> cases/IV.4.3.8.3@1985-Function-Identifier/pb5163-empty-argument-
      *> list-85).
      *>   RANDOM (5) starts the seed-5 sequence and RANDOM () returns
      *>   its next number, the same as RANDOM with no list at all
      *>   (§2023:15.75.3 AR5): SAME.
      *>   CURRENT-DATE () is the 21-character date (§2023:15.21): 21.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5163A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1 PIC 9V9(6).
       01  R2 PIC 9V9(6).
       01  N  PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R1 = FUNCTION RANDOM (5).
           COMPUTE R1 = FUNCTION RANDOM.
           COMPUTE R2 = FUNCTION RANDOM (5).
           COMPUTE R2 = FUNCTION RANDOM ().
           IF R1 = R2 DISPLAY "SAME" ELSE DISPLAY "DIFFERENT".
           COMPUTE N = FUNCTION LENGTH (FUNCTION CURRENT-DATE ()).
           DISPLAY N.
           GOBACK.
       END PROGRAM PB5163A.
      *>--- test
      *> id: pb5893_argument_fixed_receiver_85
      *> rules: [GR-8.4.3.2.4-2]
      *> accept: [85, 2014, 2023]
      *>---
      *> kb/Work PB5893 - the values an all-fixed-point argument gives
      *> under a fixed-point resultant, the evaluation a COMP-1 or
      *> COMP-2 resultant now shares
      *> (pb5893_argument_float_receiver_every_position). 1985 has no
      *> floating-point usage, so it can show only this half: the
      *> argument is an expression evaluated individually and exactly
      *> (§2023:8.4.3.2.4 GR2, cite.py --check: "its arguments are
      *> evaluated individually in the order specified"), with 18-digit
      *> items, the widest a 1985 PICTURE holds.
      *> EXPECTED, derived: X = 10**18 - 1, Y = 2.05 * 10**17 and
      *> Z = 4.1 * 10**17, so E = (Y * 100 - X * 10.25) * 4 is
      *> 4 * (2.05E19 - (1.025E19 - 10.25)) = 4.1E19 + 41: REM (E, 1000)
      *> and MOD (E, 1000) are 41; E - Z * 100 is 41, so MAX (41, 1)
      *> is 41, SUM (41, 1) 42, MEAN (41, 3) 22, and ANNUITY (0.5, 2)
      *> = 0.5 / (1 - 1 / 2.25) = 0.9 (0.9000 to 4 places, ROUNDED).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5893B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X   PIC 9(18) VALUE 999999999999999999.
       01  Y   PIC 9(18) VALUE 205000000000000000.
       01  Z   PIC 9(18) VALUE 410000000000000000.
       01  W   PIC S9(4).
       01  D4  PIC S9V9(4).
       01  W-E PIC +9999.
       01  D4-E PIC +9.9999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W = FUNCTION REM ((Y * 100 - X * 10.25) * 4, 1000).
           MOVE W TO W-E
           DISPLAY "REMX " W-E.
           COMPUTE W = FUNCTION MOD ((Y * 100 - X * 10.25) * 4, 1000).
           MOVE W TO W-E
           DISPLAY "MODX " W-E.
           COMPUTE W = FUNCTION MAX ((Y * 100 - X * 10.25) * 4
               - Z * 100, 1).
           MOVE W TO W-E
           DISPLAY "MAXX " W-E.
           COMPUTE W = FUNCTION SUM ((Y * 100 - X * 10.25) * 4
               - Z * 100, 1).
           MOVE W TO W-E
           DISPLAY "SUMX " W-E.
           COMPUTE W = FUNCTION MEAN ((Y * 100 - X * 10.25) * 4
               - Z * 100, 3).
           MOVE W TO W-E
           DISPLAY "MEANX " W-E.
           COMPUTE D4 ROUNDED = FUNCTION ANNUITY ((Y * 100 - X * 10.25)
               * 4 - Z * 100 - 40.5, 2).
           MOVE D4 TO D4-E
           DISPLAY "ANNX " D4-E.
           EXIT PROGRAM.
       END PROGRAM PB5893B.
      *>--- test
      *> id: pb5893_argument_float_receiver_every_position
      *> rules: [GR-8.4.3.2.4-2]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5893 - a function argument's evaluation technique
      *> is decided by the argument, never by the statement's
      *> receiver: an all-fixed-point argument at ANY position
      *> evaluates under a COMP-1 or COMP-2 resultant exactly as under
      *> a fixed-point one, and the resultant takes the function's
      *> value by the ordinary rules.
      *>
      *> §2023:8.4.3.2.4 GR2 (cite.py --check): "its arguments are
      *> evaluated individually in the order specified". DOC-A.1-92b
      *> makes a function binary64 only when an ARGUMENT renders as
      *> floating-point (§2023:15.4.1, cite.py --check: "the
      *> characteristics and representation of the returned value are
      *> defined by the implementor").
      *> EXPECTED, derived: E = (Y * 100 - X * 10.25) * 4 with
      *> X = 10**31 - 1 and Y = 2.05 * 10**30 is
      *> 4 * (2.05E32 - (1.025E32 - 10.25)) = 4.1E32 + 41, so
      *> REM (E, 1000) (§2023:15.77.4 RV1, cite.py --check: "The
      *> equivalent arithmetic expression is") and MOD (E, 1000) are
      *> 41, and E - Z * 100 with Z = 4.1 * 10**30 is 41: ABS 41,
      *> MAX (41, 1) 41, SUM (41, 1) 42, MEAN (41, 3) 22, and
      *> ANNUITY (0.5, 2) = 0.5 / (1 - 1 / 2.25) = 0.9 (0.9000 to 4
      *> places, ROUNDED). Each value is held exactly by COMP-1 and
      *> COMP-2 and moved ROUNDED to W or D4, so the three receivers
      *> print one value. Before the fix a floating-point resultant
      *> took every argument but MOD's onto binary64 and printed REM
      *> 672, ABS 0, MAX 1, SUM 1, MEAN 2 and ANNUITY 0.
      *> The control (DOC-A.1-92b, unchanged): FG COMP-2 VALUE 0.1
      *> makes FG * 3 a binary64 argument, 0.30000000000000004 in
      *> IEEE binary64, so REM (FG * 3, 1) is that double under both
      *> receivers, 0.30000000000000004 to 17 places.
      *> SIGNIFICANCE (kb/Work PB5893 review R1-2, R1-3: under a
      *> floating-point resultant a quotient in an argument at a
      *> numeric position that may not terminate is the 34-digit
      *> SDIDI quotient, never one cut at a fixed scale): with
      *> C = 10**18 - 1, 1 / C / C is 1.000000000000000002E-36 on the
      *> SDIDI, an approximation that lands by round-to-nearest-even
      *> (review R4-1): the double nearest it, shown as 1E-36, and in
      *> COMP-1 that double truncated (no ROUNDED) to the binary32
      *> below it, 9.9999995E-37; 1 / T with T = 3E24 is 3.333...E-25,
      *> +3.333E-25 in PIC +9.999E+99. A quotient by a literal that
      *> divides exactly stays exact: (Y * 100 - X * 10.25) * 4 / 4 is
      *> 1.025E32 + 10.25, so REM (..., 1000) is 10.25 (+10.25).
      *> A nested call keeps the significance (review R2-1, R2-2: these
      *> stopped on the lane assertion): with A = 7, ABS (ABS (A / 3) +
      *> 1) is 10/3 and ABS (- ABS (A / 3)) is 7/3, each an SDIDI
      *> approximation landing in COMP-2 by round-to-nearest-even
      *> (review R4-1): 3.3333333333333335 and 2.3333333333333335.
      *> A floating-point argument makes the function binary64
      *> (DOC-A.1-92b), also beside a quotient that keeps significance
      *> (review R3-1, R3-2): FH COMP-2 VALUE 0.5, so SUM (FH, A / 3)
      *> is the binary64 0.5 + 2.3333333333333335 = 2.8333333333333335,
      *> times 3 the binary64 8.5 (8.5 into COMP-2, +8.500E+00 into
      *> PIC +9.999E+99).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5893A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X   PIC 9(31) VALUE 9999999999999999999999999999999.
       01  Y   PIC 9(31) VALUE 2050000000000000000000000000000.
       01  Z   PIC 9(31) VALUE 4100000000000000000000000000000.
       01  F2  COMP-2.
       01  F1  COMP-1.
       01  FG  COMP-2 VALUE 0.1.
       01  W   PIC S9(4).
       01  D4  PIC S9V9(4).
       01  R17 PIC 9V9(17).
       01  C   PIC 9(18) VALUE 999999999999999999.
       01  T   PIC 9(25) VALUE 3000000000000000000000000.
       01  FS  PIC +9.999E+99.
       01  W2  PIC S99V99.
       01  A   PIC 9 VALUE 7.
       01  FH  COMP-2 VALUE 0.5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE F2 = FUNCTION REM ((Y * 100 - X * 10.25) * 4, 1000)
           COMPUTE W ROUNDED = F2  DISPLAY "REM2 " W
           COMPUTE F1 = FUNCTION REM ((Y * 100 - X * 10.25) * 4, 1000)
           COMPUTE W ROUNDED = F1  DISPLAY "REM1 " W
           COMPUTE W = FUNCTION REM ((Y * 100 - X * 10.25) * 4, 1000)
           DISPLAY "REMX " W
           COMPUTE F2 = FUNCTION MOD ((Y * 100 - X * 10.25) * 4, 1000)
           COMPUTE W ROUNDED = F2  DISPLAY "MOD2 " W
           COMPUTE F1 = FUNCTION MOD ((Y * 100 - X * 10.25) * 4, 1000)
           COMPUTE W ROUNDED = F1  DISPLAY "MOD1 " W
           COMPUTE W = FUNCTION MOD ((Y * 100 - X * 10.25) * 4, 1000)
           DISPLAY "MODX " W
           COMPUTE F2 = FUNCTION ABS ((Y * 100 - X * 10.25) * 4
               - Z * 100)
           COMPUTE W ROUNDED = F2  DISPLAY "ABS2 " W
           COMPUTE F1 = FUNCTION ABS ((Y * 100 - X * 10.25) * 4
               - Z * 100)
           COMPUTE W ROUNDED = F1  DISPLAY "ABS1 " W
           COMPUTE W = FUNCTION ABS ((Y * 100 - X * 10.25) * 4
               - Z * 100)
           DISPLAY "ABSX " W
           COMPUTE F2 = FUNCTION MAX ((Y * 100 - X * 10.25) * 4
               - Z * 100, 1)
           COMPUTE W ROUNDED = F2  DISPLAY "MAX2 " W
           COMPUTE F1 = FUNCTION MAX ((Y * 100 - X * 10.25) * 4
               - Z * 100, 1)
           COMPUTE W ROUNDED = F1  DISPLAY "MAX1 " W
           COMPUTE W = FUNCTION MAX ((Y * 100 - X * 10.25) * 4
               - Z * 100, 1)
           DISPLAY "MAXX " W
           COMPUTE F2 = FUNCTION SUM ((Y * 100 - X * 10.25) * 4
               - Z * 100, 1)
           COMPUTE W ROUNDED = F2  DISPLAY "SUM2 " W
           COMPUTE F1 = FUNCTION SUM ((Y * 100 - X * 10.25) * 4
               - Z * 100, 1)
           COMPUTE W ROUNDED = F1  DISPLAY "SUM1 " W
           COMPUTE W = FUNCTION SUM ((Y * 100 - X * 10.25) * 4
               - Z * 100, 1)
           DISPLAY "SUMX " W
           COMPUTE F2 = FUNCTION MEAN ((Y * 100 - X * 10.25) * 4
               - Z * 100, 3)
           COMPUTE W ROUNDED = F2  DISPLAY "MEAN2 " W
           COMPUTE F1 = FUNCTION MEAN ((Y * 100 - X * 10.25) * 4
               - Z * 100, 3)
           COMPUTE W ROUNDED = F1  DISPLAY "MEAN1 " W
           COMPUTE W = FUNCTION MEAN ((Y * 100 - X * 10.25) * 4
               - Z * 100, 3)
           DISPLAY "MEANX " W
           COMPUTE F2 = FUNCTION ANNUITY ((Y * 100 - X * 10.25) * 4
               - Z * 100 - 40.5, 2)
           COMPUTE D4 ROUNDED = F2  DISPLAY "ANN2 " D4
           COMPUTE F1 = FUNCTION ANNUITY ((Y * 100 - X * 10.25) * 4
               - Z * 100 - 40.5, 2)
           COMPUTE D4 ROUNDED = F1  DISPLAY "ANN1 " D4
           COMPUTE D4 ROUNDED = FUNCTION ANNUITY ((Y * 100 - X * 10.25)
               * 4 - Z * 100 - 40.5, 2)
           DISPLAY "ANNX " D4
           COMPUTE F2 = FUNCTION REM (FG * 3, 1)
           COMPUTE R17 = F2  DISPLAY "FARG2 " R17
           COMPUTE R17 = FUNCTION REM (FG * 3, 1)
           DISPLAY "FARGX " R17
           COMPUTE F2 = FUNCTION ABS (1 / C / C)  DISPLAY "SMALL2 " F2
           COMPUTE F1 = FUNCTION ABS (1 / C / C)  DISPLAY "SMALL1 " F1
           COMPUTE FS = FUNCTION ABS (1 / T)      DISPLAY "SMALLE " FS
           COMPUTE F2 = FUNCTION REM ((Y * 100 - X * 10.25) * 4 / 4,
               1000)
           COMPUTE W2 ROUNDED = F2  DISPLAY "REMQ2 " W2
           COMPUTE F2 = FUNCTION ABS (FUNCTION ABS (A / 3) + 1)
           DISPLAY "NEST1 " F2
           COMPUTE F2 = FUNCTION ABS (- FUNCTION ABS (A / 3))
           DISPLAY "NEST2 " F2
           COMPUTE F2 = FUNCTION ABS (FUNCTION SUM (FH, A / 3) * 3)
           DISPLAY "SUMF2 " F2
           COMPUTE FS = FUNCTION ABS (FUNCTION SUM (FH, A / 3) * 3)
           DISPLAY "SUMFE " FS
           GOBACK.
       END PROGRAM PB5893A.
      *>--- test
      *> id: pb5781_argument_after_non_table_name
      *> rules: [GR-8.8.1.2-5, SR-8.4.2.3.3-2, SR-8.4.3.2.3-8]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5781 - a '(' after a name that cannot be
      *> subscripted begins the NEXT item of the list it stands in,
      *> in an argument list exactly as in a subscript list (kb/Work
      *> PB136). The lists separate their items by a space (8.3.5
      *> SR1); a subscript may be written only on a table element
      *> (8.4.2.3.3 SR2); and 8.8.1.2 GR5 puts a unary-led expression
      *> that "immediately follows an identifier" in its own left
      *> parenthesis. A, B and X are no tables: A = 7, B = 3, X = 3,
      *> T (1) = 10, T (2) = 20, T (3) = 30, D2 (3, 2) = 32.
      *> L1 FUNCTION MIN (A (- B))        arguments 7, -3       = -3
      *> L2 FUNCTION MAX (A (B) 1)        arguments 7, 3, 1     = 7
      *> L3 FUNCTION MIN (B + A (- B))    arguments 10, -3      = -3
      *> L4 FUNCTION SUM (A (- B) T (1))  7 - 3 + 10            = 14
      *> L5 FUNCTION MAX (T (X) 1)        T keeps its subscript = 30
      *> L6 MIN (A (- B))   keyword-omitted (8.4.3.2.3 SR2)     = -3
      *> L7 D2 (X / 1 (B - 1))            subscripts 3, 2       = 32
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5781A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(4) VALUE 7.
       01 B PIC S9(4) VALUE 3.
       01 X PIC 9 VALUE 3.
       01 RE PIC -9999.
       01 TT.
          05 T PIC 99 OCCURS 3 TIMES.
       01 DD.
          05 D1 OCCURS 3 TIMES.
             10 D2 PIC 99 OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       P1.
           MOVE 10 TO T (1)
           MOVE 20 TO T (2)
           MOVE 30 TO T (3)
           MOVE 32 TO D2 (3, 2)
           COMPUTE RE = FUNCTION MIN (A (- B))
           DISPLAY "L1=" RE
           COMPUTE RE = FUNCTION MAX (A (B) 1)
           DISPLAY "L2=" RE
           COMPUTE RE = FUNCTION MIN (B + A (- B))
           DISPLAY "L3=" RE
           COMPUTE RE = FUNCTION SUM (A (- B) T (1))
           DISPLAY "L4=" RE
           COMPUTE RE = FUNCTION MAX (T (X) 1)
           DISPLAY "L5=" RE
           COMPUTE RE = MIN (A (- B))
           DISPLAY "L6=" RE
           DISPLAY "L7=" D2 (X / 1 (B - 1))
           GOBACK.
       END PROGRAM PB5781A.
      *>--- test
      *> id: pb5781-parenthesized-argument-not-an-expression
      *> rules: [SR-8.4.3.2.3-8, GR-8.8.1.2-5]
      *> portable: unverified
      *>---
      *> kb/Work PB5781 - the negative of
      *> pb5781_argument_after_non_table_name. A is no table, so the
      *> '(' after it begins the next argument (8.4.2.3.3 SR2), and
      *> an argument written in parentheses is a parenthesized
      *> expression; (B A) is two operands, which no expression is,
      *> so the argument list breaks 8.4.3.2.3 SR8 ("Argument-1 shall
      *> be an identifier, a literal, a boolean expression, or an
      *> arithmetic expression") at every edition: COBOL1543.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5781N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(4) VALUE 7.
       01 B PIC S9(4) VALUE 3.
       01 R PIC S9(4).
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = FUNCTION MIN (A (B A)).
           DISPLAY R.
           STOP RUN.
