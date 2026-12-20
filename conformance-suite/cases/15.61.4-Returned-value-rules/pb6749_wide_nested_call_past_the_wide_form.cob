*>--- conformance-case
*> id: pb6749_wide_nested_call_past_the_wide_form
*> rules: [RV-15.61.4-2, RV-15.62.4-1, RV-15.76.4-1, RV-15.88.4-1, RV-15.60.4-1, RV-15.59.4-1, RV-15.71.4-1, RV-15.77.4-1, RV-15.44.4-1, RV-15.64.4-1, DOC-A.1-123]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: leg 5 pins WiseOwl's 34-digit native precision for MEAN; native evaluation is implementor-defined (§2023:8.8.1.3).
      *> kb/Work PB6749 review R1-1 - a wide-row function whose work passes the 77 digits of the exact wide intermediate, over an
      *> argument that is a NESTED wide call (or an expression containing one), whose digit bound only the code generator knows.
      *> It aborted with an internal compiler error (the bind-time prediction could not see the nested call's bound); on main it
      *> fell to the SDIDI body and rounded the value to 34 digits. Past the wide form the call is formed EXACTLY on the
      *> run-time-scaled exact form. §2023:8.8.1.3 leaves native evaluation of "all integer and numeric functions" to the
      *> implementor (cite.py: OK 8.8.1.3); CLAUDE.md rule 1 takes GnuCOBOL's arbitrary-precision temporary (DOC-A.1-123, PB3953).
      *> Values by the returned-value rules: MEDIAN of two is "the arithmetic mean of the two middle values" (§2023:15.61.4 RV2);
      *> MIDRANGE is "FUNCTION MAX (argument-list) + FUNCTION MIN (argument-list)" over 2 (§2023:15.62.4 RV1); RANGE is
      *> "FUNCTION MAX (argument-list) - FUNCTION MIN (argument-list)" (§2023:15.76.4 RV1); SUM and MEAN follow "The equivalent
      *> arithmetic expression is as follows" (§2023:15.88.4 RV1, §2023:15.60.4 RV1); MAX is "the content of the argument-1 having
      *> the greatest value" (§2023:15.59.4 RV1); ORD-MAX "the ordinal number that corresponds to the position of the argument-1
      *> having the greatest value" (§2023:15.71.4 RV1); REM is argument-1 - argument-2 * "FUNCTION INTEGER-PART ((argument-1) /
      *> (argument-2))" (§2023:15.77.4 RV1). Every citation checked with cite.py: OK.
      *>
      *> EXPECTED VALUES, DERIVED (exact rational arithmetic; A = A2 = 10**31 - 1, D = 10**14 - 1):
      *>   P = ABS (A * A2 * D) = (10**31 - 1)**2 * (10**14 - 1), 76 digits, P mod 1000 = 999, P odd.
      *>   Leg 1 MEDIAN (P, 3) = (P + 3) / 2, whose last digits are ...50001: REM is +1. Work 76 + 2 = 78 digits.
      *>         (The 34-digit SDIDI image of that mean, 4.999999999999949999999999999999000E+75, gives 0.)
      *>   Leg 2 MIDRANGE (P, 3) = (P + 3) / 2 as well: +1.
      *>   Leg 3 RANGE (P, 0.1) = P - 0.1; REM of it by 1000 is 998.9. Work 77 + 1 = 78 (P aligned to scale 1).
      *>   Leg 4 SUM (P, 0.1) = P + 0.1; REM is 999.1. Work 77 + 1 = 78.
      *>   Leg 5 MEAN (P, 0.1): the exact sum divided once on the SDIDI, the value every lane forms (kb/Work PB3860, DOC-A.1-123),
      *>         34 significant digits of a 76-digit quotient, so its last 42 integer digits are 0: REM is 0.
      *>   Leg 6 MAX (P, 0.01) = P, the content of argument 1 (work 76 + 2 = 78): REM is +999.
      *>   Leg 7 ORD-MAX (P, 0.01) = 1.
      *>   Leg 8 MEDIAN (P + 2, 3) = (P + 5) / 2, an expression containing the nested call (work 77 + 2 = 79): REM is +2.
      *>   Legs 9 and 10, the unary and pair arms past the bound: Q = AP * AP * E with AP PIC 9(28)PPP = 10**31 - 1000 and
      *>         E = 10**17 - 1, 73 stated digits at scale -6, so its integer needs 79. MOD (Q, 1000007) is "argument-1 - (argument-2 *
      *>         FUNCTION INTEGER ((argument-1) / (argument-2)))" (§2023:15.64.4 RV1, cite.py: OK) = Q mod 1000007 = 392254, and
      *>         REM (INTEGER (Q), 1000007) is the same for the positive integer Q: +392254 both.
      *> Each leg fails on its own if its function past the bound crashes the compiler, or (legs 1-4, 6, 8) is evaluated on
      *> a 34-digit image.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6749WN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC S9(31) VALUE 9999999999999999999999999999999.
       01 A2 PIC S9(31) VALUE 9999999999999999999999999999999.
       01 D  PIC 9(14) VALUE 99999999999999.
       01 AP PIC 9(28)PPP VALUE 9999999999999999999999999999000.
       01 E  PIC 9(17) VALUE 99999999999999999.
       01 R  PIC S9(9).
       01 R1 PIC S9(9)V9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION REM (
               FUNCTION MEDIAN (FUNCTION ABS (A * A2 * D), 3), 1000)
           DISPLAY R
           COMPUTE R = FUNCTION REM (
               FUNCTION MIDRANGE (FUNCTION ABS (A * A2 * D), 3), 1000)
           DISPLAY R
           COMPUTE R1 = FUNCTION REM (
               FUNCTION RANGE (FUNCTION ABS (A * A2 * D), 0.1), 1000)
           DISPLAY R1
           COMPUTE R1 = FUNCTION REM (
               FUNCTION SUM (FUNCTION ABS (A * A2 * D), 0.1), 1000)
           DISPLAY R1
           COMPUTE R1 = FUNCTION REM (
               FUNCTION MEAN (FUNCTION ABS (A * A2 * D), 0.1), 1000)
           DISPLAY R1
           COMPUTE R = FUNCTION REM (
               FUNCTION MAX (FUNCTION ABS (A * A2 * D), 0.01), 1000)
           DISPLAY R
           COMPUTE R = FUNCTION ORD-MAX (
               FUNCTION ABS (A * A2 * D), 0.01)
           DISPLAY R
           COMPUTE R = FUNCTION REM (
               FUNCTION MEDIAN (FUNCTION ABS (A * A2 * D) + 2, 3), 1000)
           DISPLAY R
           COMPUTE R = FUNCTION MOD (AP * AP * E, 1000007)
           DISPLAY R
           COMPUTE R = FUNCTION REM (
               FUNCTION INTEGER (AP * AP * E), 1000007)
           DISPLAY R
           STOP RUN.
