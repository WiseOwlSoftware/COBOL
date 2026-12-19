*>--- conformance-case
*> id: pb6749_wide_floor_work_bound
*> rules: [RV-15.44.4-1, DOC-A.1-123]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6749 - a wide-form function call whose digit bound passes the 77 digits of the exact wide intermediate must not
      *> round to the 34 digits of the SDIDI when the value itself fits. FUNCTION INTEGER of a 77-digit product counted a 78th digit
      *> "for the floor" even when the argument has a fraction digit to give it back, fell to its SDIDI body and rounded.
      *> ISO §2023:15.44.4 RV1: "The returned value is the greatest integer less than or equal to the value of argument-1."
      *> (cite.py: OK 15.44.4 RV1). §2023:8.8.1.3: native arithmetic is implementor-defined for "all integer and numeric functions"
      *> (cite.py: OK 8.8.1.3), so CLAUDE.md rule 1 takes GnuCOBOL's arbitrary-precision temporary (DOC-A.1-123, PB3953) as the answer:
      *> each leg shows the EXACT value of its expression.
      *>
      *> EXPECTED VALUES, DERIVED (A = 10**31 - 1, B = 123456.7, C = 1, D = 10**14 - 1, A2 = 10**31 - 1):
      *>   A * B * C = 1234566999999999999999999999999876543.3 (77 digits declared: 31 + 31 + 15).
      *>   Leg 1 INTEGER is the greatest integer <= that value, ...876543, and REM (x, 1000) of it is +543 (the sign of the dividend).
      *>   Leg 2 the same with the 14-digit twin of C, 76 digits declared: +543 as well; the value does not depend on a picture width.
      *>   Leg 3 INTEGER of the NEGATED product is the greatest integer <= -...876543.3, which is -...876544, so REM is -544.
      *>   Leg 4 RANGE (A * A2 * D, 1) = A * A2 * D - 1; A * A2 * D ends in 999 ((-1)**3 mod 1000), so REM is +998. Its work is
      *>         76 + 1 = 77 digits, still on the wide form.
      *>   Leg 5 MEDIAN (A * A2 * C, 1, 3) is the middle of the sorted three, 3 (§2023:15.61.4 RV1); its work is 77 + 2 = 79 digits,
      *>         past the wide form, so it is formed on the run-time-scaled exact form, and the middle value 3 is exact there: +003.
      *> Each leg can fail on its own: legs 1 and 3 if INTEGER's work bound charges the carry digit of a floor to a value with a
      *> fraction, leg 2 if the width of a picture changes the answer, leg 4 if the bound moved below RANGE's one digit, leg 5 if a
      *> call past the bound stops being formed exactly.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6749WF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC S9(31) VALUE 9999999999999999999999999999999.
       01 A2 PIC S9(31) VALUE 9999999999999999999999999999999.
       01 B  PIC S9(30)V9 VALUE 123456.7.
       01 C  PIC 9(15) VALUE 1.
       01 D  PIC 9(14) VALUE 99999999999999.
       01 D1 PIC 9(14) VALUE 1.
       01 R  PIC S9(9).
       01  R-E PIC +999999999.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION REM (FUNCTION INTEGER (A * B * C), 1000)
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = FUNCTION REM (FUNCTION INTEGER (A * B * D1), 1000)
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = FUNCTION REM (FUNCTION INTEGER (0 - A * B * C), 1000)
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = FUNCTION REM (FUNCTION RANGE (A * A2 * D, 1), 1000)
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = FUNCTION REM (FUNCTION MEDIAN (A * A2 * C, 1, 3), 1000)
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
