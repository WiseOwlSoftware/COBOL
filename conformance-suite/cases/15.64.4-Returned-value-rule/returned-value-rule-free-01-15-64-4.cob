*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb65_power_receiver
*> rules: [RV-15.64.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB65 / RV-15.64.4-1 — integer-operand ** is receiver-independent and exact to the carrier.
      *> §2023:15.64.4 RV1 (MOD's EAE) with argument-1 = A ** 2 (a legal §2023:15.3 type-6 argument): the value is
      *> 999999999999999^2 mod 1000000007 = 13657001 (independent oracle), owed IDENTICALLY in every
      *> receiver and context — §2023:15.4.1 native arithmetic approximates the EXPRESSION, and §2023:15.2 GR5 makes
      *> MOD an integer function. The old receiver-bearing arm forced the FloatWorkingScale (≥9) landing
      *> onto the exact power, overflowed Int128 inside PowNativeInt, saturated, and MOD consumed the
      *> sentinel: 320612800 into S9(9)/S9(18)/S9(28) and the right answer into S9(31) — the receiver's
      *> PICTURE selected the value. Now: literal exponent → the exact wide form at scale 0; runtime-item or
      *> negative exponent → the exact carrier owning its scale at run time (CobolExact.Pow, kb/Work PB4569).
      *> REM (§2023:15.77.4) rides the same argument, the reciprocal (§2023:8.8.1.2) keeps its fraction on both
      *> arms, and 10 ** 30 stays exact (the PB18 case).
      *> X is UNSIGNED: A ** X is MOD's argument-1, which §2023:15.3 type 6 requires to ALWAYS result in an
      *> integer, and a signed exponent item can be negative (kb/Work PB5208 refuses A ** X over a signed X).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB65POWRCV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A     PIC S9(18) VALUE 999999999999999.
       01 A13   PIC S9(18) VALUE 9999999999999.
       01 A14   PIC S9(18) VALUE 99999999999999.
       01 B     PIC S9(18) VALUE 1000000007.
       01 X     PIC 9(4)   VALUE 2.
       01 XN    PIC S9(4)  VALUE -2.
       01 R9    PIC S9(9)  SIGN LEADING SEPARATE.
       01 R18   PIC S9(18) SIGN LEADING SEPARATE.
       01 R28   PIC S9(28) SIGN LEADING SEPARATE.
       01 R31   PIC S9(31) SIGN LEADING SEPARATE.
       01 R4    PIC S9(9)V9(4) SIGN LEADING SEPARATE.
       PROCEDURE DIVISION.
           COMPUTE R9  = FUNCTION MOD(A ** 2, B)
             ON SIZE ERROR DISPLAY "SIZEERR-R9"
           END-COMPUTE
           DISPLAY "W09 =" R9
           COMPUTE R18 = FUNCTION MOD(A ** 2, B)
             ON SIZE ERROR DISPLAY "SIZEERR-R18"
           END-COMPUTE
           DISPLAY "W18 =" R18
           COMPUTE R28 = FUNCTION MOD(A ** 2, B)
             ON SIZE ERROR DISPLAY "SIZEERR-R28"
           END-COMPUTE
           DISPLAY "W28 =" R28
           COMPUTE R31 = FUNCTION MOD(A ** 2, B)
             ON SIZE ERROR DISPLAY "SIZEERR-R31"
           END-COMPUTE
           DISPLAY "W31 =" R31
           DISPLAY "DSP =" FUNCTION MOD(A ** 2, B)
           IF FUNCTION MOD(A ** 2, B) = 13657001
               DISPLAY "IF  =RIGHT"
           ELSE
               DISPLAY "IF  =WRONG"
           END-IF
           COMPUTE R18 = FUNCTION MOD(A13 ** 2, B)
           END-COMPUTE
           DISPLAY "B13 =" R18
           COMPUTE R18 = FUNCTION MOD(A14 ** 2, B)
           END-COMPUTE
           DISPLAY "B14 =" R18
           COMPUTE R18 = FUNCTION REM(A ** 2, B)
           END-COMPUTE
           DISPLAY "REM =" R18
           COMPUTE R18 = FUNCTION MOD(A ** X, B)
           END-COMPUTE
           DISPLAY "RTX =" R18
           COMPUTE R31 = A ** 2
           END-COMPUTE
           DISPLAY "POW =" R31
           COMPUTE R4 = 2 ** -2
           DISPLAY "NEGL=" R4
           COMPUTE R4 = 2 ** XN
           DISPLAY "NEGI=" R4
           COMPUTE R31 = 10 ** 30
           DISPLAY "T30 =" R31
           IF A ** X = A ** 2
               DISPLAY "EQAR=SAME"
           ELSE
               DISPLAY "EQAR=DIFFER"
           END-IF
           GOBACK.
END PROGRAM PB65POWRCV.
*>--- test
*> id: pb6766_mod_rem_past_the_wide_form_below_2002
*> rules: [RV-15.64.4-1]
*> portable: unverified
*>---
      *> kb/Work PB6766 - the negative of pb6766_mod_rem_past_the_wide_form. The wide form's 77 digits exist because COBOL-2002 allows
      *> fixed-point items of 19 through 31 digits; COBOL-85 limits a numeric item: "The number of digit positions that can be described
      *> by the PICTURE character-string must range from 1 to 18 inclusive" (§1985:VI.5.9.4 GR3a), so a PICTURE of 31 digits is refused by
      *> code COBOL0802 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6766MODREMM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC S9(31) VALUE 9999999999999999999999999999999.
       01 R  PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION MOD (A * A, 1000)
           DISPLAY R
           STOP RUN.
*>--- test
*> id: pb6766_mod_rem_past_the_wide_form
*> rules: [RV-15.64.4-1, RV-15.77.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB6766 - MOD and REM of arguments whose work passes the wide form's 77 digits are formed exactly, never cut to the
      *> SDIDI's 34 digits. §2023:15.64.4 RV1 returns argument-1 - (argument-2 * FUNCTION INTEGER (argument-1 / argument-2)) and
      *> §2023:15.77.4 RV1 argument-1 - (argument-2 * FUNCTION INTEGER-PART (argument-1 / argument-2)). Here argument-1 is V = AP * AP * E
      *> (79 digits) and argument-2 is M = A * A2 (62 digits), so the returned value has up to 62 digits, more than the SDIDI's 34 and more
      *> than any receiver holds; the program therefore subtracts the exact expected value and shows the difference plus 7 (7 appears
      *> only when the function's value was exact). By exact arithmetic (independent oracle, Python integers):
      *>   V mod M     = 99999999998002000000000000019960000000099999899999999999000002
      *>                 (H1 = 9999999999800200000000000001996, L1 = 0000000099999899999999999000002)
      *>   (-V) mod M  = 1997999999999999980019999999900000100000000000999999
      *>                 (H2 = 0000000000199799999999999998001, L2 = 9999999900000100000000000999999)
      *>   REM (-V, M) = -(V mod M); MOD (-V, M) floors to M - (V mod M).
      *> The 34-digit image of V mod M differs from the exact value, so the difference was not 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6766MODREM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A   PIC S9(31) VALUE 9999999999999999999999999999999.
       01 A2  PIC S9(31) VALUE 9999999999999999999999999999999.
       01 AP  PIC 9(28)PPP VALUE 9999999999999999999999999999000.
       01 NAP PIC S9(28)PPP VALUE -9999999999999999999999999999000.
       01 E   PIC 9(17) VALUE 99999999999999999.
       01 H1  PIC 9(31) VALUE 9999999999800200000000000001996.
       01 L1  PIC 9(31) VALUE 0000000099999899999999999000002.
       01 H2  PIC 9(31) VALUE 0000000000199799999999999998001.
       01 L2  PIC 9(31) VALUE 9999999900000100000000000999999.
       01 RB  PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE RB = FUNCTION MOD (AP * AP * E, A * A2) - (H1 * 10 ** 31 + L1) + 7
           DISPLAY "MOD  " RB
           COMPUTE RB = FUNCTION REM (AP * AP * E, A * A2) - (H1 * 10 ** 31 + L1) + 7
           DISPLAY "REM  " RB
           COMPUTE RB = FUNCTION MOD (NAP * AP * E, A * A2) - (H2 * 10 ** 31 + L2) + 7
           DISPLAY "NMOD " RB
           COMPUTE RB = FUNCTION REM (NAP * AP * E, A * A2) + (H1 * 10 ** 31 + L1) + 7
           DISPLAY "NREM " RB
           GOBACK.
END PROGRAM PB6766MODREM.
