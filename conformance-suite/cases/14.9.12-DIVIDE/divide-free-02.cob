*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb2923_divide_remainder_float_usage_standard_decimal
*> rules: [GR-14.9.12.4-5, GR-14.9.12.4-6, GR-14.9.12.4-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB2923 - DIVIDE ... GIVING identifier-3 REMAINDER identifier-4 WHEN IDENTIFIER-3 IS A BINARY
      *> FLOATING-POINT ITEM (FLOAT-LONG, FLOAT-SHORT). ARITHMETIC IS STANDARD-DECIMAL (the SDIDI twin of pb2923_divide_remainder_float_usage; the same values: the quotient and
      *> the remainder are SDIDI expressions, 14.9.12.4 1) and 7), and the subsidiary quotient is the SDIDI quotient truncated into the format).
      *>
      *> 14.9.12.4 6) b): "The quotient is then formed as specified in General rule 1 and stored in identifier-3 as
      *> specified in 14.7.7" - the REMAINDER phrase does not change what identifier-3 holds. 6) c): "a subsidiary
      *> quotient is developed that is signed and derived from the quotient by truncation of digits at the least
      *> significant end and that has the same number of digits and the same decimal point location as the data item
      *> referenced by identifier-3". A binary floating-point item has neither a digit count nor a fixed decimal point,
      *> only a format, so the subsidiary quotient is the quotient truncated (toward zero) into that format; 7): "the
      *> remainder is the result of multiplying the subsidiary quotient and the divisor and subtracting the product
      *> from the dividend". Before PB2923 the quotient was truncated at a FIXED scale of 0 (FLOAT-LONG, FLOAT-SHORT), so
      *> the whole quotient below 1 was lost (the remainder was the whole dividend) and the quotient STORED was an integer.
      *>
      *> The floating-point items are read through MOVE to a fixed-point item, which converts the item's exact value
      *> and truncates (14.6.8.2 and the documented conversion manner, docs/CONFORMANCE.md, kb/Work PB77), so the
      *> expectations do not depend on how DISPLAY writes a float.
      *> Worked by hand:
      *>   B1  1000 / 3: the binary64 nearest 333.33333... is 333.33333333333331438...; MOVEd to 9 places 333.333333333;
      *>       the remainder 1000 - 3 * 333.33333333333331438 = 5.7E-14 is 0.000000 at 6 places.
      *>   B2  1 / 3E24: 3.3333...E-25, a positive binary64 (its first six decimals past the 24th are 333333); the
      *>       remainder 1 - 3.33...E-25 * 3E24 is 1.1E-16 or less, 0.00 at 2 places (the old compiler left 1.00).
      *>   B3  2 / 3 into FLOAT-SHORT: without ROUNDED the quotient is truncated into the format (14.7.4.3 2), 10)):
      *>       11184810 * 2**-24 = 0.66666662693023681640625 (the binary32 nearest, 11184811 * 2**-24, lies ABOVE 2/3);
      *>       MOVEd to 9 places 0.666666626; remainder 2 - 3 * 0.66666662693023681640625 = 2**-23 =
      *>       0.00000011920928955078125.
      *>   B4  10 / 3 into FLOAT-SHORT: 13981013 * 2**-22 = 3.3333332538604736328125; MOVEd 3.333333253; remainder
      *>       10 - 3 * 3.3333332538604736328125 = 0.0000002384185791015625.
      *>   B5  -2 / 3: the same, negated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2923FLSD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FL   USAGE FLOAT-LONG.
       01 FS   USAGE FLOAT-SHORT.
       01 HUGE PIC 9(25) VALUE 3000000000000000000000000.
       01 T9   PIC S9(3)V9(9).
       01 T30  PIC V9(30).
       01 R2   PIC 9V99.
       01 R5   PIC S9(5)V9(6).
       01 R30  PIC S9V9(30).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE 1000 BY 3 GIVING FL REMAINDER R5.
           MOVE FL TO T9.
           DISPLAY "B1 [" T9 "] [" R5 "]".
           DIVIDE 1 BY HUGE GIVING FL REMAINDER R2.
           MOVE FL TO T30.
           DISPLAY "B2 [" T30 "] [" R2 "]".
           DIVIDE 2 BY 3 GIVING FS REMAINDER R30.
           MOVE FS TO T9.
           DISPLAY "B3 [" T9 "] [" R30 "]".
           DIVIDE 10 BY 3 GIVING FS REMAINDER R30.
           MOVE FS TO T9.
           DISPLAY "B4 [" T9 "] [" R30 "]".
           DIVIDE -2 BY 3 GIVING FS REMAINDER R30.
           MOVE FS TO T9.
           DISPLAY "B5 [" T9 "] [" R30 "]".
           GOBACK.
       END PROGRAM PB2923FLSD.
*>--- test
*> id: pb2923_divide_remainder_float_below_2002
*> rules: [GR-14.9.12.4-6]
*> portable: unverified
*>---
      *> PB2923 - the negative twin of pb2923_divide_remainder_float_usage and pb2923_divide_remainder_float_edited.
      *> The floating-point usages (FLOAT-LONG, FLOAT-SHORT) and the floating-point numeric-edited PICTURE (symbol E) are
      *> COBOL-2002 introductions, so at COBOL-85 the data items that are the receivers of the quotient are refused
      *> (COBOL0900, an edition gate) and no rule of 14.9.12.4 6) c) applies to the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2923FL85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FL   USAGE FLOAT-LONG.
       01 FE   PIC +9.99E+99.
       01 R5   PIC S9(5)V9(6).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE 1000 BY 3 GIVING FL REMAINDER R5.
           DIVIDE 1000 BY 3 GIVING FE REMAINDER R5.
           STOP RUN.
       END PROGRAM PB2923FL85.
*>--- test
*> id: pb84_sdidi_intermediate_consumers
*> rules: [GR-14.9.12.4-6, GR-14.9.12.4-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB84 + PB85. Under NATIVE arithmetic an integer power is an
      *> SDIDI intermediate (PB69 — one `**` arm, Dec-carried), and every
      *> consumer of a rendered intermediate that had only a native arm was a
      *> Roslyn error on conforming COBOL: the sign condition (§2023:8.8.4.7 —
      *> `IF 9 ** TWO + (180 - 90) IS NOT POSITIVE`, NIST NC250A), SET
      *> pointer UP/DOWN BY (SET, §2023:14.9.39 Format 10), ALLOCATE … CHARACTERS
      *> (§2023:14.9.3), CALL … BY VALUE arithmetic-expression (§2023:14.9.4), and
      *> INVOKE … BY CONTENT arithmetic-expression (§2023:14.9.23). PB85: DIVIDE
      *> … REMAINDER (§2023:14.9.12.4 GR7) over a FLOAT-LONG sender snapshotted
      *> the double into an Int128 — CS0266. Expected values are the algebraic
      *> results: 12² = 144; 9⁵ = 59049; 2⁻² + 1 = 1.25; 7.5 / 2 → quotient 3
      *> (§2023:14.9.12.4 GR6c truncates at the receiver's scale), remainder
      *> 7.5 − 3 × 2 = 1.5 (GR7); 17 / 7.5 → 2, remainder 17 − 2 × 7.5 = 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB84NATIVE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CPB84X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O   USAGE OBJECT REFERENCE CPB84X.
       01 A   PIC 9(4) VALUE 12.
       01 B   PIC 9(4) VALUE 5.
       01 F   USAGE FLOAT-LONG VALUE 7.5.
       01 Q   PIC 9(4).
       01 R   PIC 9(4)V99.
       01 P   USAGE POINTER.
       01 P2  USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
      *> §2023:8.8.4.7 sign conditions over a native integer power.
           IF A ** 2 IS POSITIVE DISPLAY "T1 POSITIVE"
              ELSE DISPLAY "T1 WRONG" END-IF.
           IF A ** 2 - 200 IS NEGATIVE DISPLAY "T2 NEGATIVE"
              ELSE DISPLAY "T2 WRONG" END-IF.
           IF A ** 2 - 144 IS ZERO DISPLAY "T3 ZERO"
              ELSE DISPLAY "T3 WRONG" END-IF.
           IF A ** 2 - 144 IS NOT ZERO DISPLAY "T4 WRONG"
              ELSE DISPLAY "T4 NOT-ZERO IS FALSE" END-IF.
           IF 9 ** B - 59049 IS ZERO DISPLAY "T5 ZERO"
              ELSE DISPLAY "T5 WRONG" END-IF.
           IF 0 - 9999 ** 3 IS NEGATIVE DISPLAY "T6 NEGATIVE"
              ELSE DISPLAY "T6 WRONG" END-IF.
           IF A ** 2 IS POSITIVE AND B ** 2 - 25 IS ZERO
              DISPLAY "T7 COMPOUND" ELSE DISPLAY "T7 WRONG" END-IF.
      *> §2023:14.9.39 Format 10 — SET pointer UP BY / DOWN BY an SDIDI amount.
           ALLOCATE 10 CHARACTERS RETURNING P.
           SET P2 TO P.
           SET P UP BY A ** 2.
           IF P NOT = P2 DISPLAY "T8 MOVED" ELSE DISPLAY "T8 WRONG" END-IF.
           SET P DOWN BY A ** 2.
           IF P = P2 DISPLAY "T8 BACK" ELSE DISPLAY "T8 WRONG" END-IF.
           FREE P2.
      *> §2023:14.9.3 — ALLOCATE arithmetic-expression CHARACTERS.
           ALLOCATE A ** 2 CHARACTERS RETURNING P.
           IF P NOT = NULL DISPLAY "T9 ALLOCATED"
              ELSE DISPLAY "T9 WRONG" END-IF.
           FREE P.
      *> §2023:14.9.4 — CALL … BY VALUE arithmetic-expression.
           CALL "PB84SUB" AS NESTED USING BY VALUE A ** 2.
           CALL "PB84SUB" AS NESTED USING BY VALUE (2 ** -2 + 1).
      *> §2023:14.9.23 — INVOKE … BY CONTENT arithmetic-expression.
           INVOKE CPB84X "NEW" RETURNING O.
           INVOKE O "TAKEN" USING BY CONTENT A ** 2.
           INVOKE O "TAKEF" USING BY CONTENT 2 ** -2 + 1.
      *> §2023:14.9.12.4 GR6c/GR7 — DIVIDE … REMAINDER over a float sender (PB85).
           DIVIDE F BY 2 GIVING Q REMAINDER R.
           DISPLAY "T12 Q=" Q " R=" R.
           DIVIDE 17 BY F GIVING Q REMAINDER R.
           DISPLAY "T13 Q=" Q " R=" R.
           DIVIDE A BY B GIVING Q REMAINDER R.
           DISPLAY "T14 Q=" Q " R=" R.
           GOBACK.

      *> kb/Work PB131 - AS NESTED requires CONTAINMENT (§2023:14.9.4.3 SR15 sentence 2, enforced at bind).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB84SUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4)V9(4).
       PROCEDURE DIVISION USING BY VALUE V.
           DISPLAY "SUB V=" V.
           GOBACK.
       END PROGRAM PB84SUB.
       END PROGRAM PB84NATIVE.

       IDENTIFICATION DIVISION.
       CLASS-ID. CPB84X INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKEN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(6).
       PROCEDURE DIVISION USING P.
       M.
           DISPLAY "N=[" P "]".
       END METHOD TAKEN.
       METHOD-ID. TAKEF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9V99.
       PROCEDURE DIVISION USING P.
       M.
           DISPLAY "F=[" P "]".
       END METHOD TAKEF.
       END OBJECT.
       END CLASS CPB84X.
*>--- test
*> id: l1_divide_remainder_backmultiply_size_error
*> rules: [GR-14.9.12.4-7]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO §2023:14.9.12.4 GR7 — "When native arithmetic is in effect, the remainder is the result of
      *> multiplying the subsidiary quotient and the divisor and subtracting the product from the
      *> dividend."
      *> (cite.py --check 14.9.12.4 "the remainder is the result of multiplying the subsidiary quotient and
      *> the divisor and subtracting the product from the dividend" -> OK, §2023:14.9.12.4 General rules 7.)
      *>
      *> THE PRODUCT GR7 NAMES IS AN INTERMEDIATE, AND §2023:14.7.5 GOVERNS IT. Case 5 of the SIZE ERROR
      *> phrase's list raises the size error condition "if native arithmetic is in effect and the
      *> implementor defines that the range of values allowed for the intermediate data item is to be
      *> checked" - and the range is the VALUE's (CONFORMANCE.md DOC-A.1-179, kb/Work PB3538). The
      *> operands satisfy §2023:14.7.7 SR2's composite of 12 + 14 = 26 digits. The product
      *> of 14.9.12.4 rule 7, (subsidiary quotient) x (divisor), is about 10**12, carried at 14 + 14 = 28 fraction digits. Its
      *> UNSCALED form is of the order 10**40, past any 128-bit integer, but its value is not: the
      *> back-multiply is formed exactly on the 256-bit lane, so no size error is raised.
      *> DERIVED BEFORE MEASURING. BQ = 999999999999.999999999 / 1.00000000000001 truncated at 14
      *> places = 999999999999.98999999900000 (the exact quotient is 999999999999.98999999900000010...).
      *> BR = BD - BQ x BV = 999999999999.999999999 - 999999999999.99999999899999989999999
      *>    = 0.0000000000000001000000100000, truncated into 9(12)V9(9): 0.
      *>   OVF=NONE BQ=999999999999.98999999900000 BR=000000000000.000000000
      *> The failures this discriminates: a silent wrap of the back-multiply (a wrong BR), and the
      *> former checked Int128 multiply, which raised the size error for the product's SCALE although
      *> its value is in range (OVF=SIZEERR with BR unchanged at 7).
      *>
      *> EDITION. The 26-digit receiver needs the 2014 arithmetic range; the version matrix owns the gate
      *> below it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DIVOVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BD PIC 9(12)V9(9) VALUE 999999999999.999999999.
       01 BV PIC 9V9(14)    VALUE 1.00000000000001.
       01 BQ PIC 9(12)V9(14).
       01 BR PIC 9(12)V9(9) VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE BV INTO BD GIVING BQ REMAINDER BR
               ON SIZE ERROR DISPLAY "OVF=SIZEERR BR=" BR
               NOT ON SIZE ERROR DISPLAY "OVF=NONE BQ=" BQ " BR=" BR
           END-DIVIDE
           GOBACK.
END PROGRAM L1DIVOVF.
