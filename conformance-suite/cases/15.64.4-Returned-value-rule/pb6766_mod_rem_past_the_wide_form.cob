*>--- conformance-case
*> id: pb6766_mod_rem_past_the_wide_form
*> rules: [RV-15.64.4-1, RV-15.77.4-1]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: MOD/REM over 79-digit native operands: precision is implementor-defined (§2023:8.8.1.3).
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
           STOP RUN.
