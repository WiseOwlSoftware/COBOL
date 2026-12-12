*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb124_keyword_positions
*> rules: [AR-15.3-7, FMT-15.50.2, FMT-15.96.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB124 (AR-15.3-7 / FMT-15.96.2) — the intrinsic phrase keywords bind POSITIONALLY, and a
      *> word in a non-keyword position is the user's own name. ISO 15.50.2: LENGTH(argument-1 [PHYSICAL]) —
      *> PHYSICAL is not a reserved word (8.10 has no row), so a data item NAMED PHYSICAL is legal and
      *> LENGTH(PHYSICAL) measures IT (3 here); the old unordered swallow consumed the name as the keyword
      *> and degraded the call to zero arguments. LENGTH(WS-G PHYSICAL) is the keyword form (10 — this
      *> implementation's PHYSICAL is transparent, 15.50.4 r8 determination). ISO 15.96.2 places TRIM's
      *> [LEADING|TRAILING] AFTER argument-1 (the figure notes: a plain bracket between argument-1 and the
      *> repeated argument-2). ISO 15.87.2 places [ANYCASE] [FIRST|LAST] before each SUBSTITUTE pair in that
      *> order: "aAa" with ANYCASE FIRST "a"->"z" replaces only the FIRST case-insensitive match: "zAa".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB124KP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PHYSICAL PIC X(3) VALUE "abc".
       01 WS-G.
          05 A PIC X(4).
          05 B PIC X(6).
       01 R PIC 9(3).
       01 RS PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION LENGTH(PHYSICAL)
           IF R = 3 DISPLAY "NAME OK" ELSE DISPLAY "NAME BAD " R END-IF
           COMPUTE R = FUNCTION LENGTH(WS-G PHYSICAL)
           IF R = 10 DISPLAY "KEYW OK" ELSE DISPLAY "KEYW BAD " R END-IF
           MOVE FUNCTION TRIM("  x " LEADING) TO RS
           IF RS = "x " DISPLAY "TRIM OK" ELSE DISPLAY "TRIM BAD [" RS "]"
           END-IF
           MOVE FUNCTION SUBSTITUTE("aAa" ANYCASE FIRST "a" "z") TO RS
           IF RS = "zAa" DISPLAY "SUBS OK" ELSE DISPLAY "SUBS BAD [" RS "]"
           END-IF
           GOBACK.
END PROGRAM PB124KP.
*>--- test
*> id: pb124-trim-keyword-after-arg2
*> rules: [AR-15.3-7, FMT-15.96.2]
*> portable: unverified
*>---
      *> ISO 15.96.2 fixes the order: argument-1 [LEADING|TRAILING] [argument-2]... - the keyword group
      *> precedes every argument-2. The old order-free walk took it anywhere (kb/Work PB124, AR-15.3-7 /
      *> FMT-15.96.2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB124NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RS PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION TRIM("xx" "y" LEADING) TO RS
           STOP RUN.
*>--- test
*> id: pb64t4-locale-function-name-undeclared
*> rules: [AR-15.3-8, AR-15.51.3-4, AR-15.52.3-3, AR-15.53.3-4]
*> portable: unverified
*>---
      *> ISO 15.52.3 r3: "Locale-name-1 shall be associated with a locale in the SPECIAL-NAMES paragraph." NOPE is no
      *> LOCALE clause's name - the ONE undeclared-locale-name diagnostic (COBOL1664) citing this function's rule
      *> (kb/Work PB64 T4; DESIGN-locale-facility 7 rule a: one code, every site).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T4UND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(20).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-DATE("20260819" NOPE) TO S.
           STOP RUN.
*>--- test
*> id: pb64t5-case-phrase-name-undeclared
*> rules: [AR-15.3-8, RV-15.57.4-2, RV-15.97.4-2, FMT-15.57.2, FMT-15.97.2]
*> portable: unverified
*>---
      *> ISO 15.97.2 / 15.97.4 r2: the LOCALE phrase of UPPER-CASE names a locale-name of the SPECIAL-NAMES LOCALE clause;
      *> NOPE is none - COBOL1664 (kb/Work PB64 T5; the phrase was refused by name with COBOL1518 before T5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T5PUND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION UPPER-CASE("abc" LOCALE NOPE) TO S.
           STOP RUN.
*>--- test
*> id: national-of-wrong-category
*> rules: [AR-15.3-9, AR-15.66.3-1]
*> portable: unverified
*>---
*> ISO 15.66.3 rule 1: FUNCTION NATIONAL-OF argument-1 shall be of class alphabetic or alphanumeric —
*> a national argument is the inverse direction (FUNCTION DISPLAY-OF, 15.26). Also exercises the
*> 15.66.3 rule 2 arm indirectly: argument-2 shall be category national. COBOL1546 (P10 wave).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGNOF1P10N.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC N(3) VALUE N"ABC".
01 W-R PIC N(3).
PROCEDURE DIVISION.
MAIN.
    MOVE FUNCTION NATIONAL-OF(W-N) TO W-R.
    STOP RUN.
*>--- test
*> id: pb4162_table_all_argument_held_below_2002
*> rules: [GR-8.4.3.2.4-2, AR-15.3-14]
*> portable: unverified
*>---
      *> kb/Work PB4162 - the negative of pb4162_table_all_argument_held_for_order. The user-defined function whose activation
      *> follows the table(ALL) argument is a COBOL-2002 introduction (the FUNCTION-ID paragraph, ISO 11.5), so the program is
      *> refused by name at 85 - COBOL0900, the introduction gate.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB4162N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(8).
       01 L-R PIC 9(8).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           MOVE L-X TO L-R.
           GOBACK.
       END FUNCTION PB4162N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4162NEG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB4162N
           FUNCTION MAX INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-F PIC 9(4) OCCURS 3 VALUE 7.
       01 WS-LO PIC 9(8) VALUE 0.
       01 WS-R  PIC 9(8).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE WS-R = FUNCTION MAX (WS-F (ALL), FUNCTION PB4162N (WS-LO))
           STOP RUN.
       END PROGRAM PB4162NEG.
*>--- test
*> id: pb4162_table_all_dynamic_capacity_held_below_2014
*> rules: [GR-8.4.3.2.4-2, AR-15.3-14]
*> portable: unverified
*>---
      *> kb/Work PB4162 - the negative of pb4162_table_all_dynamic_capacity_held_for_order. A dynamic-capacity table (the OCCURS
      *> DYNAMIC clause, ISO §2023:13.18.38 Format 4) is a COBOL-2014 introduction, so the program is refused by name at 2002 and
      *> 85 - COBOL0900, the introduction gate (at 85 the user-defined function reference is the first refusal).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB4162M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(8).
       01 L-R PIC 9(8).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           MOVE L-X TO L-R.
           GOBACK.
       END FUNCTION PB4162M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4162NEGDYN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB4162M
           FUNCTION MAX INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-D OCCURS DYNAMIC PIC 9(3).
       01 WS-LO PIC 9(8) VALUE 0.
       01 WS-R  PIC 9(8).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE WS-R = FUNCTION MAX (WS-D (ALL), FUNCTION PB4162M (WS-LO))
           STOP RUN.
       END PROGRAM PB4162NEGDYN.
*>--- test
*> id: pb4162_table_all_dynamic_capacity_held_for_order
*> rules: [GR-8.4.3.2.4-2, AR-15.3-14]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4162 - the dynamic-capacity leg of pb4162_table_all_argument_held_for_order. ISO §2023:8.4.3.2.4 GR2 evaluates a
      *> function's arguments "individually in the order specified in the list of arguments, from left to right" (cite.py: OK
      *> 8.4.3.2.4 2)), and §2023:15.3 AR14 makes T (ALL) a sequence of arguments, each evaluated at its place in the list; "If the
      *> subscript ALL is specified for a dynamic-capacity table, the range of values of the subscript is from 1 to the current
      *> capacity of the table" (cite.py: OK 15.3 14)). The range is read when the argument is evaluated, so a later argument's
      *> user-defined function activation that lowers the capacity (SET CAP TO 1, §2023:14.9.39 Format 14) cannot shorten it.
      *> The activation (PB4162D) adds 100 to the first three occurrences of D and 5 to the occurrences of the nested table ND,
      *> and sets the capacity of D to 1; the answers are over the occurrences the tables held when the call was reached:
      *>   DYN-SUM  SUM (D (ALL), 0) = 10 + 20 + 30 = 60;  afterwards CAP = 1 and D (1) = 110
      *>   DYN-OMAX ORD-MAX (D (ALL), 0) = 3 (§2023:15.71.4 RV1, cite.py: OK 15.71.4 1)) - the third occurrence is the greatest
      *>   DYN-NEST MAX (MAX (D (ALL), 1), 0) = 30, the nested call naming ALL held as the call it is
      *>   NEST     SUM (ND (ALL, ALL), 0) with ND = 1 2 / 3 (a dynamic-capacity table nested in a fixed table has a capacity PER
      *>            OUTER OCCURRENCE: row 1 holds two, row 2 one) = 6;  afterwards ND (1, 1) = 6
      *> Read after the activation the sums would be 110 and 21.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB4162D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DYN EXTERNAL.
          05 D OCCURS DYNAMIC CAPACITY IN CAP PIC 9(3).
       01 NEST EXTERNAL.
          05 NR OCCURS 2 TIMES.
             10 ND OCCURS DYNAMIC PIC 9(2).
       LINKAGE SECTION.
       01 L-X PIC 9(8).
       01 L-R PIC 9(8).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           ADD 100 TO D (1) D (2) D (3).
           ADD 5 TO ND (1, 1) ND (1, 2) ND (2, 1).
           SET CAP TO 1.
           MOVE L-X TO L-R.
           GOBACK.
       END FUNCTION PB4162D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4162DYN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB4162D
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DYN EXTERNAL.
          05 D OCCURS DYNAMIC CAPACITY IN CAP PIC 9(3).
       01 NEST EXTERNAL.
          05 NR OCCURS 2 TIMES.
             10 ND OCCURS DYNAMIC PIC 9(2).
       01 WS-LO PIC 9(8) VALUE 0.
       01 WS-R  PIC S9(5).
       01 WS-C  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           PERFORM LOAD-DATA
           COMPUTE WS-R = FUNCTION SUM (D (ALL), FUNCTION PB4162D (WS-LO))
           MOVE CAP TO WS-C
           DISPLAY "DYN-SUM=" WS-R " CAP=" WS-C " D1=" D (1)
           PERFORM LOAD-DATA
           COMPUTE WS-R = FUNCTION ORD-MAX (D (ALL), FUNCTION PB4162D (WS-LO))
           MOVE CAP TO WS-C
           DISPLAY "DYN-OMAX=" WS-R " CAP=" WS-C
           PERFORM LOAD-DATA
           COMPUTE WS-R = FUNCTION MAX (FUNCTION MAX (D (ALL), 1), FUNCTION PB4162D (WS-LO))
           MOVE CAP TO WS-C
           DISPLAY "DYN-NEST=" WS-R " CAP=" WS-C
           PERFORM LOAD-DATA
           COMPUTE WS-R = FUNCTION SUM (ND (ALL, ALL), FUNCTION PB4162D (WS-LO))
           DISPLAY "NEST=" WS-R " ND11=" ND (1, 1)
           GOBACK.
       LOAD-DATA.
           SET CAP TO 3
           MOVE 10 TO D (1)
           MOVE 20 TO D (2)
           MOVE 30 TO D (3)
           MOVE 1 TO ND (1, 1)
           MOVE 2 TO ND (1, 2)
           MOVE 3 TO ND (2, 1).
       END PROGRAM PB4162DYN.
*>--- test
*> id: pb4162_table_all_argument_held_for_order
*> rules: [GR-8.4.3.2.4-2, AR-15.3-14, DOC-A.1-92]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4162 - ISO §2023:8.4.3.2.4 GR2: "At the time reference is made to a function, its arguments are evaluated
      *> individually in the order specified in the list of arguments, from left to right." (cite.py: OK 8.4.3.2.4 2)).
      *> §2023:15.3 AR14: "When ALL is specified as a subscript, the effect is as if each table element associated with that
      *> subscript position were specified. The order of the implicit specification of each occurrence is from left to right,
      *> with ..." (cite.py: OK 15.3 14)): T (ALL) is a SEQUENCE of arguments, each evaluated where it stands in the list, so
      *> the elements are read BEFORE a later argument's user-defined function activation changes them.
      *> The activation (PB4162B) adds 100 to every element of the tables below, sets the OCCURS DEPENDING object to 1 and
      *> overwrites the text table; every call below names a table(ALL) argument BEFORE that activation, so each answer is
      *> computed over the values the tables held when the call was reached. Before the fix the ALL operand was enumerated where
      *> the call renders, after the activation: the MAX answered 121.5, the SUM 334, and the ODO table was read at count 1.
      *> After every call "F1" shows the first element of F, 121.5 = 21.5 + 100, which proves the activation ran and changed it.
      *> Data (reloaded before each call): F = 21.5 5.0 7.5 (PIC 9(4)V9); G = 1 2 3 / 4 5 6 (2 rows of 3, PIC S9(3));
      *> OD = 10 20 30 under OCCURS 1 TO 5 DEPENDING ON CNT (CNT = 3); S = AA BB CC (PIC X(2)).
      *> The filler argument is the activation's result, which equals its argument: 0 (LO) or 99999999 (HI).
      *>   MAX   MAX (F (ALL), 0)                        = 21.5
      *>   MIN   MIN (F (ALL), 99999999)                 = 5.0
      *>   SUM   SUM (F (ALL), 0) = 21.5 + 5.0 + 7.5     = 34.0
      *>   MEAN  MEAN (F (ALL), 0) = 34.0 / 4 = 8.5 - "the arithmetic mean (average) of its arguments" (§2023:15.60.1, cite.py: OK
      *>         15.60.1), the activation's 0 being the fourth argument
      *>   MEDIAN MEDIAN (F (ALL), 0): 0 5.0 7.5 21.5, an even count, "the arithmetic mean of the two middle values"
      *>         (§2023:15.61.4 RV2, cite.py: OK 15.61.4 2)) = 6.25
      *>   G-SUM  SUM (G (ALL, ALL), 0) = 21;  G-ROW SUM (G (2, ALL), 0) = 4 + 5 + 6 = 15;  G-COL SUM (G (ALL, 1), 0) = 1 + 4 = 5
      *>   G-OMAX ORD-MAX (G (ALL, ALL), 0) = 6 - "the ordinal number that corresponds to the position of the argument-1 having the
      *>         greatest value" (§2023:15.71.4 RV1, cite.py: OK 15.71.4 1)): the sixth implicit specification, the rightmost ALL varying fastest
      *>   G-OMIN ORD-MIN (G (ALL, ALL), 0) = 7 - the least value is the activation's 0, the seventh argument, after the six
      *>         elements (§2023:15.72.4 RV1, cite.py: OK 15.72.4 1))
      *>   ODO    SUM (OD (ALL), 0) = 10 + 20 + 30 = 60 - the range of the ALL subscript is CNT's value when the argument is
      *>          evaluated (§2023:15.3 AR14), 3; read after the activation (CNT = 1) it would be 110
      *>   TEXT   MIN (S (ALL), PB4162A) = AA - "the content of the argument-1 having the least value" (§2023:15.63.4 RV1, cite.py: OK
      *>          15.63.4 1)) of AA BB CC and the activation's QQ; read after the activation (S = ZZ ZZ ZZ) it would be QQ
      *>   NEST   MAX (MAX (F (ALL), 1), 0) = 21.5, the nested call naming ALL held as the call it is (the argument to its left)
      *>   NESTOD MIN (MAX (OD (ALL), 1), 99999999) = 30
      *> And the held call answers what the unheld one does: FUNCTION LENGTH of the nested MAX measured with a literal filler
      *> (nothing to hold) and with the activation as filler is the SAME length (the temporary's description is the
      *> implementor's, §2023:15.4.1 and docs/CONFORMANCE.md DOC-A.1-92, so no length is asserted, only that holding changes none).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB4162B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T EXTERNAL.
          05 WS-F PIC 9(4)V9 OCCURS 3.
          05 WS-G OCCURS 2.
             10 WS-GC PIC S9(3) OCCURS 3.
          05 WS-CNT PIC 9.
          05 WS-S PIC X(2) OCCURS 3.
          05 WS-OD PIC 9(3) OCCURS 1 TO 5 DEPENDING ON WS-CNT.
       LINKAGE SECTION.
       01 L-X PIC 9(8).
       01 L-R PIC 9(8).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           ADD 100 TO WS-F (1) WS-F (2) WS-F (3).
           ADD 100 TO WS-GC (1, 1) WS-GC (1, 2) WS-GC (1, 3).
           ADD 100 TO WS-GC (2, 1) WS-GC (2, 2) WS-GC (2, 3).
           ADD 100 TO WS-OD (1) WS-OD (2) WS-OD (3).
           MOVE 1 TO WS-CNT.
           MOVE L-X TO L-R.
           GOBACK.
       END FUNCTION PB4162B.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB4162A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T EXTERNAL.
          05 WS-F PIC 9(4)V9 OCCURS 3.
          05 WS-G OCCURS 2.
             10 WS-GC PIC S9(3) OCCURS 3.
          05 WS-CNT PIC 9.
          05 WS-S PIC X(2) OCCURS 3.
          05 WS-OD PIC 9(3) OCCURS 1 TO 5 DEPENDING ON WS-CNT.
       LINKAGE SECTION.
       01 L-R PIC X(2).
       PROCEDURE DIVISION RETURNING L-R.
       P.
           MOVE "ZZ" TO WS-S (1) WS-S (2) WS-S (3).
           MOVE "QQ" TO L-R.
           GOBACK.
       END FUNCTION PB4162A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4162.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB4162B
           FUNCTION PB4162A
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T EXTERNAL.
          05 WS-F PIC 9(4)V9 OCCURS 3.
          05 WS-G OCCURS 2.
             10 WS-GC PIC S9(3) OCCURS 3.
          05 WS-CNT PIC 9.
          05 WS-S PIC X(2) OCCURS 3.
          05 WS-OD PIC 9(3) OCCURS 1 TO 5 DEPENDING ON WS-CNT.
       01 WS-LO PIC 9(8) VALUE 0.
       01 WS-HI PIC 9(8) VALUE 99999999.
       01 WS-R  PIC S9(5)V99.
       01 WS-I  PIC 9(4).
       01 WS-U  PIC 9(4).
       01 WS-H  PIC 9(4).
       01 WS-X  PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           PERFORM LOAD-DATA
           COMPUTE WS-R = FUNCTION MAX (WS-F (ALL), FUNCTION PB4162B (WS-LO))
           DISPLAY "MAX=" WS-R " F1=" WS-F (1)
           PERFORM LOAD-DATA
           COMPUTE WS-R = FUNCTION MIN (WS-F (ALL), FUNCTION PB4162B (WS-HI))
           DISPLAY "MIN=" WS-R " F1=" WS-F (1)
           PERFORM LOAD-DATA
           COMPUTE WS-R = FUNCTION SUM (WS-F (ALL), FUNCTION PB4162B (WS-LO))
           DISPLAY "SUM=" WS-R " F1=" WS-F (1)
           PERFORM LOAD-DATA
           COMPUTE WS-R = FUNCTION MEAN (WS-F (ALL), FUNCTION PB4162B (WS-LO))
           DISPLAY "MEAN=" WS-R " F1=" WS-F (1)
           PERFORM LOAD-DATA
           COMPUTE WS-R = FUNCTION MEDIAN (WS-F (ALL), FUNCTION PB4162B (WS-LO))
           DISPLAY "MEDIAN=" WS-R " F1=" WS-F (1)
           PERFORM LOAD-DATA
           COMPUTE WS-R = FUNCTION SUM (WS-GC (ALL, ALL), FUNCTION PB4162B (WS-LO))
           DISPLAY "G-SUM=" WS-R " F1=" WS-F (1)
           PERFORM LOAD-DATA
           COMPUTE WS-R = FUNCTION SUM (WS-GC (2, ALL), FUNCTION PB4162B (WS-LO))
           DISPLAY "G-ROW=" WS-R " F1=" WS-F (1)
           PERFORM LOAD-DATA
           COMPUTE WS-R = FUNCTION SUM (WS-GC (ALL, 1), FUNCTION PB4162B (WS-LO))
           DISPLAY "G-COL=" WS-R " F1=" WS-F (1)
           PERFORM LOAD-DATA
           COMPUTE WS-I = FUNCTION ORD-MAX (WS-GC (ALL, ALL), FUNCTION PB4162B (WS-LO))
           DISPLAY "G-OMAX=" WS-I " F1=" WS-F (1)
           PERFORM LOAD-DATA
           COMPUTE WS-I = FUNCTION ORD-MIN (WS-GC (ALL, ALL), FUNCTION PB4162B (WS-LO))
           DISPLAY "G-OMIN=" WS-I " F1=" WS-F (1)
           PERFORM LOAD-DATA
           COMPUTE WS-R = FUNCTION SUM (WS-OD (ALL), FUNCTION PB4162B (WS-LO))
           DISPLAY "ODO=" WS-R " CNT=" WS-CNT
           PERFORM LOAD-DATA
           MOVE FUNCTION MIN (WS-S (ALL), FUNCTION PB4162A) TO WS-X
           DISPLAY "TEXT=" WS-X " S1=" WS-S (1)
           PERFORM LOAD-DATA
           COMPUTE WS-R = FUNCTION MAX (FUNCTION MAX (WS-F (ALL), 1), FUNCTION PB4162B (WS-LO))
           DISPLAY "NEST=" WS-R " F1=" WS-F (1)
           PERFORM LOAD-DATA
           COMPUTE WS-R = FUNCTION MIN (FUNCTION MAX (WS-OD (ALL), 1), FUNCTION PB4162B (WS-HI))
           DISPLAY "NESTOD=" WS-R " CNT=" WS-CNT
           PERFORM LOAD-DATA
           MOVE FUNCTION LENGTH (FUNCTION MAX (FUNCTION MAX (WS-F (ALL), 1), 0)) TO WS-U
           MOVE FUNCTION LENGTH (FUNCTION MAX (FUNCTION MAX (WS-F (ALL), 1), FUNCTION PB4162B (WS-LO))) TO WS-H
           IF WS-U = WS-H DISPLAY "NEST LENGTH SAME" ELSE DISPLAY "NEST LENGTH DIFFERENT" END-IF
           GOBACK.
       LOAD-DATA.
           MOVE 21.5 TO WS-F (1)
           MOVE 5.0 TO WS-F (2)
           MOVE 7.5 TO WS-F (3)
           MOVE 1 TO WS-GC (1, 1)
           MOVE 2 TO WS-GC (1, 2)
           MOVE 3 TO WS-GC (1, 3)
           MOVE 4 TO WS-GC (2, 1)
           MOVE 5 TO WS-GC (2, 2)
           MOVE 6 TO WS-GC (2, 3)
           MOVE 3 TO WS-CNT
           MOVE 10 TO WS-OD (1)
           MOVE 20 TO WS-OD (2)
           MOVE 30 TO WS-OD (3)
           MOVE "AA" TO WS-S (1)
           MOVE "BB" TO WS-S (2)
           MOVE "CC" TO WS-S (3).
       END PROGRAM PB4162.
