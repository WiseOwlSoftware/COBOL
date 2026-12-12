*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4753_negation_and_even_median_beside_a_float_item_land_by_the_binary64_below_2002
*> rules: [RV-15.61.4-2]
*> portable: unverified
*>---
      *> kb/Work PB4753: the refused twin of pb4753_negation_and_even_median_beside_a_float_item_land_by_the_binary64. USAGE FLOAT-LONG is a
      *> COBOL-2002 introduction, so below 2002 the data description is refused and no float item exists.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4753NGB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DS   USAGE FLOAT-LONG VALUE 0.0001.
       01 AF   USAGE FLOAT-LONG.
       01 FUN3 PIC S9(3) VALUE -3.
       PROCEDURE DIVISION.
           COMPUTE AF = FUNCTION MEDIAN (DS FUNCTION EXP10 (FUN3))
           STOP RUN.
       END PROGRAM PB4753NGB.
*>--- test
*> id: pb4791_even_median_through_a_table_all_lands_by_the_binary64_below_2002
*> rules: [RV-15.61.4-2]
*> portable: unverified
*>---
      *> kb/Work PB4791: the refused twin of pb4791_even_median_through_a_table_all_lands_by_the_binary64. USAGE FLOAT-LONG is a
      *> COBOL-2002 introduction, so below 2002 the data description is refused and no float item exists.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4791TBB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 T USAGE FLOAT-LONG OCCURS 1 TIMES.
       01 AF   USAGE FLOAT-LONG.
       01 FUN3 PIC S9(3) VALUE -3.
       PROCEDURE DIVISION.
           COMPUTE AF = FUNCTION MEDIAN (T (ALL) FUNCTION EXP10 (FUN3))
           STOP RUN.
       END PROGRAM PB4791TBB.
*>--- test
*> id: pb4827_even_median_through_a_dynamic_capacity_table_all_lands_by_the_binary64_below_2014
*> rules: [RV-15.61.4-2]
*> portable: unverified
*>---
      *> kb/Work PB4827: the refused twin of pb4827_even_median_through_a_dynamic_capacity_table_all_lands_by_the_binary64. OCCURS DYNAMIC
      *> is a COBOL-2014 addition (ISO 13.18.38 Format 4), so below 2014 the data description is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4827DYB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TC.
          05 U USAGE FLOAT-LONG OCCURS DYNAMIC CAPACITY IN CAP FROM 1 TO 4.
       01 AF   USAGE FLOAT-LONG.
       01 FUN3 PIC S9(3) VALUE -3.
       PROCEDURE DIVISION.
           SET CAP TO 3
           COMPUTE AF = FUNCTION MEDIAN (U (ALL) FUNCTION EXP10 (FUN3))
           STOP RUN.
       END PROGRAM PB4827DYB.
*>--- test
*> id: pb4827_even_median_through_a_run_time_table_all_lands_by_the_binary64_below_2002
*> rules: [RV-15.61.4-2]
*> portable: unverified
*>---
      *> kb/Work PB4827: the refused twin of pb4827_even_median_through_a_run_time_table_all_lands_by_the_binary64. USAGE FLOAT-LONG is a
      *> COBOL-2002 introduction, so below 2002 the data description is refused and no float item exists.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4827ODB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N    PIC 9 VALUE 3.
       01 TC.
          05 U USAGE FLOAT-LONG OCCURS 1 TO 4 DEPENDING ON N.
       01 AF   USAGE FLOAT-LONG.
       01 FUN3 PIC S9(3) VALUE -3.
       PROCEDURE DIVISION.
           COMPUTE AF = FUNCTION MEDIAN (U (ALL) FUNCTION EXP10 (FUN3))
           STOP RUN.
       END PROGRAM PB4827ODB.
*>--- test
*> id: pb6749_wide_nested_call_past_the_wide_form_below_2002
*> rules: [RV-15.61.4-2]
*> portable: unverified
*>---
      *> kb/Work PB6749 review R1-1 - the negative of pb6749_wide_nested_call_past_the_wide_form. The wide form's 77 digits exist
      *> because COBOL-2002 allows fixed-point items of 19 through 31 digits; COBOL-85 limits a numeric item: "The number of digit
      *> positions that can be described by the PICTURE character-string must range from 1 to 18 inclusive" (§1985:VI.5.9.4 GR3a,
      *> cite.py: OK), so a PICTURE of 31 digits is refused by code COBOL0802 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6749WM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC S9(31) VALUE 9999999999999999999999999999999.
       01 R  PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION REM (
               FUNCTION MEDIAN (FUNCTION ABS (A * A), 3), 1000)
           DISPLAY R
           STOP RUN.
*>--- test
*> id: pb4753_negation_and_even_median_beside_a_float_item_land_by_the_binary64
*> rules: [RV-15.61.4-2, RV-15.59.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4753 (after PB4622, PB4730): a binary64 that is an engine's APPROXIMATION keeps the double it came from when it is
      *> SELECTED, and a binary64 receiver lands that double, not the truncation of its shortest decimal one binary64 below it.
      *> Two operations on such a value are not a selection, and each lands as the binary64 evaluation of its own expression:
      *>   N1  the negation of a selected approximation: the sign flip of a binary64 is exact, so - MAX (DS EXP10 (-3)) is the double
      *>       - EXP10 (-3). EXP10 (-3) is the double nearest 0.001 (it lies ABOVE 0.001; its decimal truncated lands one below).
      *>   N2  the negation of a selected float item: - MAX (DT 0) is - DT, DT = 0.1.
      *>   M1  an even MEDIAN (15.61.4 r2: "the returned value is the arithmetic mean of the two middle values", cite.py: OK 15.61.4 2))
      *>       of a float item and an approximation is the mean of the two middle values in binary64 (15.4.1: "an implementor-defined
      *>       approximation of the value of that expression", cite.py: OK 15.4.1), the double of (DS + EXP10 (-3)) / 2, the
      *>       equivalent arithmetic expression, and not an exact mean of the two values truncated into the binary64.
      *>   M2  the same with the item above the approximation: (DQ + EXP10 (-3)) / 2.
      *>   M3  an odd MEDIAN keeps the selection: MEDIAN (DS EXP10 (-3) DQ) is the middle value, the approximation: EQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4753NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DS   USAGE FLOAT-LONG VALUE 0.0001.
       01 DQ   USAGE FLOAT-LONG VALUE 0.5.
       01 DT   USAGE FLOAT-LONG VALUE 0.1.
       01 AF   USAGE FLOAT-LONG.
       01 BF   USAGE FLOAT-LONG.
       01 FUN3 PIC S9(3) VALUE -3.
       PROCEDURE DIVISION.
           COMPUTE AF = - FUNCTION MAX (DS FUNCTION EXP10 (FUN3))
           COMPUTE BF = - FUNCTION EXP10 (FUN3)
           IF AF = BF DISPLAY "N1 EQ" ELSE DISPLAY "N1 NE" END-IF
           COMPUTE AF = - FUNCTION MAX (DT 0)
           COMPUTE BF = - DT
           IF AF = BF DISPLAY "N2 EQ" ELSE DISPLAY "N2 NE" END-IF
           COMPUTE AF = FUNCTION MEDIAN (DS FUNCTION EXP10 (FUN3))
           COMPUTE BF = (DS + FUNCTION EXP10 (FUN3)) / 2
           IF AF = BF DISPLAY "M1 EQ" ELSE DISPLAY "M1 NE" END-IF
           COMPUTE AF = FUNCTION MEDIAN (DQ FUNCTION EXP10 (FUN3))
           COMPUTE BF = (DQ + FUNCTION EXP10 (FUN3)) / 2
           IF AF = BF DISPLAY "M2 EQ" ELSE DISPLAY "M2 NE" END-IF
           COMPUTE AF = FUNCTION MEDIAN (DS FUNCTION EXP10 (FUN3) DQ)
           IF AF = FUNCTION EXP10 (FUN3) DISPLAY "M3 EQ" ELSE DISPLAY "M3 NE" END-IF
           GOBACK.
       END PROGRAM PB4753NEG.
*>--- test
*> id: pb4791_even_median_through_a_table_all_lands_by_the_binary64
*> rules: [RV-15.61.4-2, RV-15.61.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4791 (after PB4753): an even MEDIAN is the arithmetic mean of the two middle values (15.61.4 r2: "the returned value is
      *> the arithmetic mean of the two middle values", cite.py: OK 15.61.4 2)), a NEW value and not a selection. Beside a binary64 item the
      *> equivalent arithmetic expression is evaluated in binary64 (15.4.1: "an implementor-defined approximation of the value of that
      *> expression", cite.py: OK 15.4.1), and a binary64 receiver lands that double. The number of occurrences of argument-1 is the
      *> number of elements a table(ALL) argument stands for (15.3 14): "When ALL is specified as a subscript, the effect is as if each
      *> table element associated with that subscript position were specified", cite.py: OK 15.3 14)), so a fixed table has a bind-time
      *> count and its parity decides the lane exactly as the same elements written out do.
      *>   M1  T (ALL) of one element and EXP10 (-3): two values, the double of (T (1) + EXP10 (-3)) / 2.
      *>   M2  U (ALL) of three elements and EXP10 (-3): four values 0.0001 0.001 0.5 0.7, the two middle values are EXP10 (-3) and U (2),
      *>       the double of (U (2) + EXP10 (-3)) / 2.
      *>   M3  V (ALL) of two elements and EXP10 (-3): three values, odd (15.61.4 1), so the middle value 0.001 is SELECTED, the
      *>       approximation itself (EXP10 (-3) is the double nearest 0.001 and lies above it: its decimal truncated lands one binary64
      *>       below): EQ.
      *>   M4  the elements written out agree with the table: MEDIAN (U (1) U (2) U (3) EXP10 (-3)) = M2's value: EQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4791TBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 T USAGE FLOAT-LONG OCCURS 1 TIMES.
       01 TC.
          05 U USAGE FLOAT-LONG OCCURS 3 TIMES.
       01 TD.
          05 V USAGE FLOAT-LONG OCCURS 2 TIMES.
       01 AF   USAGE FLOAT-LONG.
       01 BF   USAGE FLOAT-LONG.
       01 FUN3 PIC S9(3) VALUE -3.
       PROCEDURE DIVISION.
           MOVE 0.0001 TO T (1)
           MOVE 0.0001 TO U (1)
           MOVE 0.5 TO U (2)
           MOVE 0.7 TO U (3)
           MOVE 0.0001 TO V (1)
           MOVE 0.5 TO V (2)
           COMPUTE AF = FUNCTION MEDIAN (T (ALL) FUNCTION EXP10 (FUN3))
           COMPUTE BF = (T (1) + FUNCTION EXP10 (FUN3)) / 2
           IF AF = BF DISPLAY "M1 EQ" ELSE DISPLAY "M1 NE" END-IF
           COMPUTE AF = FUNCTION MEDIAN (U (ALL) FUNCTION EXP10 (FUN3))
           COMPUTE BF = (U (2) + FUNCTION EXP10 (FUN3)) / 2
           IF AF = BF DISPLAY "M2 EQ" ELSE DISPLAY "M2 NE" END-IF
           COMPUTE AF = FUNCTION MEDIAN (V (ALL) FUNCTION EXP10 (FUN3))
           IF AF = FUNCTION EXP10 (FUN3) DISPLAY "M3 EQ" ELSE DISPLAY "M3 NE" END-IF
           COMPUTE BF = FUNCTION MEDIAN (U (1) U (2) U (3) FUNCTION EXP10 (FUN3))
           COMPUTE AF = (U (2) + FUNCTION EXP10 (FUN3)) / 2
           IF BF = AF DISPLAY "M4 EQ" ELSE DISPLAY "M4 NE" END-IF
           GOBACK.
       END PROGRAM PB4791TBL.
*>--- test
*> id: pb4827_even_median_through_a_dynamic_capacity_table_all_lands_by_the_binary64
*> rules: [RV-15.61.4-2, RV-15.61.4-1]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4827, the dynamic-capacity arm of pb4827_even_median_through_a_run_time_table_all_lands_by_the_binary64: a table(ALL)
      *> over an OCCURS DYNAMIC table stands for as many elements as the table's current capacity (15.3 14), a run-time fact, so the
      *> parity of the MEDIAN's argument count (15.61.4 1) odd, 15.61.4 2) even) is decided when the call runs and an even count is the
      *> binary64 mean of the two middle values beside binary64 arguments (15.4.1).
      *>   M1  capacity 3: with EXP10 (-3) four values, the double of (U (2) + EXP10 (-3)) / 2.
      *>   M2  capacity 2: three values, the middle one is SELECTED, the approximation itself: EQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4827DYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TC.
          05 U USAGE FLOAT-LONG OCCURS DYNAMIC CAPACITY IN CAP FROM 1 TO 4.
       01 AF   USAGE FLOAT-LONG.
       01 BF   USAGE FLOAT-LONG.
       01 FUN3 PIC S9(3) VALUE -3.
       PROCEDURE DIVISION.
           SET CAP TO 4
           MOVE 0.0001 TO U (1)
           MOVE 0.5 TO U (2)
           MOVE 0.7 TO U (3)
           MOVE 0.8 TO U (4)
           SET CAP TO 3
           COMPUTE AF = FUNCTION MEDIAN (U (ALL) FUNCTION EXP10 (FUN3))
           COMPUTE BF = (U (2) + FUNCTION EXP10 (FUN3)) / 2
           IF AF = BF DISPLAY "M1 EQ" ELSE DISPLAY "M1 NE" END-IF
           SET CAP TO 2
           COMPUTE AF = FUNCTION MEDIAN (U (ALL) FUNCTION EXP10 (FUN3))
           IF AF = FUNCTION EXP10 (FUN3) DISPLAY "M2 EQ" ELSE DISPLAY "M2 NE" END-IF
           GOBACK.
       END PROGRAM PB4827DYN.
*>--- test
*> id: pb4827_even_median_through_a_run_time_table_all_lands_by_the_binary64
*> rules: [RV-15.61.4-2, RV-15.61.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4827 (after PB4791): the number of occurrences of argument-1 is the number of elements a table(ALL) argument stands for
      *> (15.3 14): "When ALL is specified as a subscript, the effect is as if each table element associated with that subscript position
      *> were specified", cite.py: OK 15.3 14)). Over an OCCURS DEPENDING table that count is a RUN-TIME fact, so whether the value is a
      *> selection (15.61.4 1), odd) or the arithmetic mean of the two middle values (15.61.4 2), even, cite.py: OK 15.61.4 2)) is decided
      *> when the call runs. The mean is a NEW value: beside binary64 arguments the equivalent arithmetic expression is evaluated in
      *> binary64 (15.4.1: "an implementor-defined approximation of the value of that expression", cite.py: OK 15.4.1), exactly as for
      *> the fixed table of pb4791, and a binary64 receiver lands that double.
      *>   M1  N = 3: U (ALL) holds 0.0001 0.5 0.7, with EXP10 (-3) four values, the two middle ones are EXP10 (-3) and U (2): the double of
      *>       (U (2) + EXP10 (-3)) / 2.
      *>   M2  N = 2: three values 0.0001 0.5 and EXP10 (-3), odd, so the middle value is SELECTED, the approximation itself: EQ.
      *>   M3  N = 1: two values, the double of (U (1) + EXP10 (-3)) / 2.
      *>   M4  N = 3 again: the elements written out agree with the table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4827ODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N    PIC 9 VALUE 4.
       01 TC.
          05 U USAGE FLOAT-LONG OCCURS 1 TO 4 DEPENDING ON N.
       01 AF   USAGE FLOAT-LONG.
       01 BF   USAGE FLOAT-LONG.
       01 FUN3 PIC S9(3) VALUE -3.
       PROCEDURE DIVISION.
           MOVE 0.0001 TO U (1)
           MOVE 0.5 TO U (2)
           MOVE 0.7 TO U (3)
           MOVE 0.8 TO U (4)
           MOVE 3 TO N
           COMPUTE AF = FUNCTION MEDIAN (U (ALL) FUNCTION EXP10 (FUN3))
           COMPUTE BF = (U (2) + FUNCTION EXP10 (FUN3)) / 2
           IF AF = BF DISPLAY "M1 EQ" ELSE DISPLAY "M1 NE" END-IF
           MOVE 2 TO N
           COMPUTE AF = FUNCTION MEDIAN (U (ALL) FUNCTION EXP10 (FUN3))
           IF AF = FUNCTION EXP10 (FUN3) DISPLAY "M2 EQ" ELSE DISPLAY "M2 NE" END-IF
           MOVE 1 TO N
           COMPUTE AF = FUNCTION MEDIAN (U (ALL) FUNCTION EXP10 (FUN3))
           COMPUTE BF = (U (1) + FUNCTION EXP10 (FUN3)) / 2
           IF AF = BF DISPLAY "M3 EQ" ELSE DISPLAY "M3 NE" END-IF
           MOVE 3 TO N
           COMPUTE AF = FUNCTION MEDIAN (U (ALL) FUNCTION EXP10 (FUN3))
           COMPUTE BF = FUNCTION MEDIAN (U (1) U (2) U (3) FUNCTION EXP10 (FUN3))
           IF AF = BF DISPLAY "M4 EQ" ELSE DISPLAY "M4 NE" END-IF
           GOBACK.
       END PROGRAM PB4827ODO.
*>--- test
*> id: pb4827_median_under_a_standard_mode_is_the_sdidi_mean
*> rules: [RV-15.61.4-2, RV-15.62.4-1]
*> accept: [2023]
*> portable: unverified
*>---
*> kb/Work PB4827 review R2-1: under ARITHMETIC IS STANDARD-DECIMAL (ISO 11.9.4 GR1) the mean of the two middle values of an even MEDIAN
*> list (ISO 15.61.4 2)) is the arithmetic expression (A + B) / 2 whose every step is an SDIDI of 34 digits (ISO 15.4.1), so DISPLAY
*> shows the same value COMPUTE stores and MIDRANGE shows. A = 12345678901234567890123456, B = .004999999: A + B has 35 digits,
*> ...456.004999999, and its 34-digit form is ...456.00500000 (the dropped digit 9 rounds up under NEAREST-EVEN); half of it is
*> 6172839450617283945061728.0025. (Native arithmetic shows the exact ...728.0024999995, the PB4826 golden.)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4827STD.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL
    INTERMEDIATE ROUNDING IS NEAREST-EVEN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9(31) VALUE 12345678901234567890123456.
01 B PIC V9(9) VALUE 0.004999999.
01 W PIC 9(25)V9(6).
PROCEDURE DIVISION.
    DISPLAY "M1 " FUNCTION MEDIAN (A B)
    DISPLAY "D1 " FUNCTION MIDRANGE (A B)
    COMPUTE W = FUNCTION MEDIAN (A B)
    DISPLAY "W1 " W
    GOBACK.
END PROGRAM PB4827STD.
*>--- test
*> id: pb6749_wide_nested_call_past_the_wide_form
*> rules: [RV-15.61.4-2, RV-15.62.4-1, RV-15.76.4-1, RV-15.88.4-1, RV-15.60.4-1, RV-15.59.4-1, RV-15.71.4-1, RV-15.77.4-1, RV-15.44.4-1, RV-15.64.4-1, DOC-A.1-123]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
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
           GOBACK.
END PROGRAM PB6749WN.
