*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: w70c-pb1117-turn-below-2002
*> rules: [GR-14.6.13.2-1, GR-14.6.13.2-2]
*> portable: unverified
*>---
      *> kb/Work PB1117 — THE EDITION FLOOR OF §2023:14.6.13.2 GR2 ON THE ITEM-IDENTIFICATION LANE.
      *>   cite.py --check 14.6.13.2 "The EC-DATA-INCOMPATIBLE exception condition is set to exist for a class
      *>     condition and a VALIDATE statement when invalid data is detected during item identification"
      *>     -> OK §2023:14.6.13.2 GR1
      *> The rule's only observable consequence is the exception condition, and a program can request that it
      *> be checked only from COBOL-2002 onward: the >>TURN directive (§2023:7.3.25) is a 2002 introduction, so at
      *> --std 85 the version-conformance pass rejects it (COBOL0900). The subscripted reference below is
      *> legal COBOL-85; delete the first line and it compiles at 85, which is what makes COBOL0900 here
      *> attributable to the directive and to nothing else. The positive half is
      *> 2002/w70c_pb1117_item_identification_incompatible.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W70CN85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 N PIC 9.
       01 TX VALUE "ABCDE".
          05 TE PIC X OCCURS 5.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "2" TO G
           DISPLAY TE(N)
           STOP RUN.
*>--- test
*> id: w70c_pb1117_item_identification_incompatible
*> rules: [GR-14.6.13.2-1, GR-14.6.13.2-2]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1117 — ISO §2023:14.6.13.2 GR2 ON THE ITEM-IDENTIFICATION LANE: a numeric data item used as a
      *> SUBSCRIPT, a REFERENCE-MODIFICATION position, or the OCCURS DEPENDING object is a numeric SENDING item
      *> referenced during the execution of the statement, so invalid content in it sets EC-DATA-INCOMPATIBLE —
      *> and it does so INSIDE a class condition too, because the class-condition exemption covers the item the
      *> test examines, never the subscript that locates it.
      *>
      *> THE RULES, --check validated:
      *>   cite.py --check 14.6.13.2 "When the content of a numeric sending item that is not described with a
      *>     standard floating-point usage is referenced during the execution of a statement and the content of
      *>     that sending operand would evaluate to false in a numeric class condition" -> OK §2023:14.6.13.2 GR2
      *>   cite.py --check 14.6.13.2 "The EC-DATA-INCOMPATIBLE exception condition is set to exist for a class
      *>     condition and a VALIDATE statement when invalid data is detected during item identification"
      *>     -> OK §2023:14.6.13.2 GR1  (NOTE 1: "a subscript reference during a class test could cause the
      *>     EC-DATA-INCOMPATIBLE exception condition to exist")
      *>   cite.py --check 8.4.2.3.4 "the subscript is the result of the evaluation of arithmetic-expression-1"
      *>     -> OK §2023:8.4.2.3.4 GR1b — the subscript is the item's VALUE: its sign and its P scaling count.
      *>
      *> The group MOVEs plant character content in G, so N/K/S/NP are stored as their character images (the
      *> only storage that can hold content failing the class test). >>TURN is COBOL-2002 (§2023:7.3.25);
      *> negative/w70c-pb1117-turn-below-2002 pins its refusal below that.
      *>
      *> WHY EACH LEG CAN FAIL (the pre-PB1117 build decoded every one of these images through a tolerant digit
      *> scan, raised nothing on legs 1-4, read S = -1 as occurrence 1 and NP = 20 as occurrence 2):
      *>   1  MOVE TE(N) TO X with N = "A"             -> RAISED EC-DATA-INCOMPATIBLE; X unchanged (ABCDE).
      *>   2  IF TE(N) IS ALPHABETIC (the same N)      -> RAISED EC-DATA-INCOMPATIBLE (rule 1's NOTE 1).
      *>   3  MOVE X(N:1) TO X                         -> RAISED EC-DATA-INCOMPATIBLE.
      *>   4  MOVE OG TO X with the ODO object K = "A" -> RAISED EC-DATA-INCOMPATIBLE.
      *>   5  valid N = 3, K = 2: DISPLAY TE(N) -> C, and OG's current two occurrences -> [AB   ]; no raise.
      *>   6  S = -1: DISPLAY TE(S) -> RAISED EC-BOUND-SUBSCRIPT (§2023:8.4.2.3.4 GR2: "less than one").
      *>   7  NP PIC 9P = 20: DISPLAY TE(NP) -> T, the twentieth occurrence.
      *>   8  CNT = 05 — five conditions, exactly one per raising leg.
       >>TURN EC-DATA-INCOMPATIBLE EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W70CPB1117.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 N PIC 9.
          05 K PIC 9.
          05 S PIC S9.
          05 NP PIC 9P.
       01 OG.
          05 OE PIC X OCCURS 1 TO 5 DEPENDING ON K.
       01 TX VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123".
          05 TE PIC X OCCURS 30.
       01 X PIC X(5) VALUE "ABCDE".
       01 CNT PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE
                                         EC-BOUND-SUBSCRIPT.
       D1P.
           ADD 1 TO CNT
           DISPLAY "RAISED " FUNCTION EXCEPTION-STATUS.
           RESUME NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE "A3" TO G
           MOVE TE(N) TO X
           DISPLAY "1 X=" X
           IF TE(N) IS ALPHABETIC
               DISPLAY "2 ALPHABETIC"
           END-IF
           DISPLAY "2 DONE"
           MOVE X(N:1) TO X
           DISPLAY "3 X=" X
           MOVE "AB" TO OG
           MOVE "3A" TO G
           MOVE OG TO X
           DISPLAY "4 X=" X
           MOVE "32" TO G
           MOVE OG TO X
           DISPLAY "5 " TE(N) " [" X "]"
           MOVE -1 TO S
           DISPLAY "6 " TE(S)
           DISPLAY "6 DONE"
           MOVE 20 TO NP
           DISPLAY "7 " TE(NP)
           DISPLAY "8 CNT=" CNT
           STOP RUN.
*>--- test
*> id: pb230_incompatible_boolean_sending
*> rules: [GR-14.6.13.2-1, GR-14.9.8.4-3]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> PB230 - ISO 14.6.13.2 rule 1, the BOOLEAN sibling of rule 2: "When the content of a boolean sending item
      *> is referenced during the execution of a statement and the content of that sending operand would evaluate
      *> to false in a boolean class condition, the result of the reference is undefined and an
      *> EC-DATA-INCOMPATIBLE exception condition is set to exist, except in the following circumstances: - a
      *> sending item is referenced in a class condition, or - a sending item is processed in a VALIDATE
      *> statement."  The boolean class condition is 8.8.4.4.4 GR3 e: "the condition is true if the content of the
      *> data item referenced by identifier-1 consists entirely of the boolean values '0' and '1'".
      *> A category-boolean item's storage is one character per boolean position (13.18.40.4 GR14's
      *> representation license), so a REDEFINES window over it can deposit a character that is no boolean value
      *> at all - and both channels that READ such an item must report it: the value channel (a boolean
      *> expression operand, L2) and the character channel (DISPLAY, L1).
      *> (The zero-length leg, L4 - a reference that does not touch the incompatible content raises nothing - needs
      *> a zero-length reference modification, which is legal only under the COBOL-2023 directive
      *> REF-MOD-ZERO-LENGTH, so it lives in conformance:cases/_unassigned/pb230_zero_length_boolean_operand.)
      *> EC-DATA-INCOMPATIBLE is fatal (Table 13), so RESUME AT NEXT STATEMENT abandons the raising statement:
      *> L1 prints nothing after its marker and L2 leaves RB holding what L0 stored.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB230BOOLSEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GB.
          05 BB PIC 1(4).
       01 XB REDEFINES GB PIC X(4).
       01 RB PIC 1(8).
       01 ZL PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       H-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE B"1010" TO BB.
           DISPLAY "L0 valid content".
           COMPUTE RB = BB.
           DISPLAY "   BB=[" BB "] RB=[" RB "]".
           MOVE "1Q01" TO XB.
           DISPLAY "L1 DISPLAY (character channel)".
           DISPLAY "   BB=[" BB "]".
           DISPLAY "L2 COMPUTE (value channel)".
           COMPUTE RB = BB.
           DISPLAY "   RB=[" RB "]".
           DISPLAY "L3 B-NOT of the same operand".
           COMPUTE RB = B-NOT BB.
           DISPLAY "   RB=[" RB "]".
           STOP RUN.
*>--- test
*> id: pb230_incompatible_sending_sweep
*> rules: [GR-14.6.13.2-2, GR-14.9.2.4-6, GR-14.9.8.4-1, GR-14.9.12.4-3]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> PB230 - ISO 14.6.13.2 rule 2: "When the content of a numeric sending item that is not described with a
      *> standard floating-point usage is referenced during the execution of a statement and the content of that
      *> sending operand would evaluate to false in a numeric class condition, the result of the reference is
      *> undefined and an EC-DATA-INCOMPATIBLE exception condition is set to exist, except in the following
      *> circumstances: - a sending item is referenced in a class condition, or - a sending item is processed in a
      *> VALIDATE statement."  The rule is NOT statement-specific (rule 4 is - it names a de-editing MOVE), so it
      *> reaches every reference: each arithmetic statement's operands (14.9.2.4 GR6 / 14.9.44.4 GR4 / 14.9.26.4 /
      *> 14.9.12.4 GR3 / 14.9.8.4 GR1a all point at 14.6.13.2), a relation condition, a sign condition, DISPLAY,
      *> and a numeric MOVE (14.9.25.4 GR6 d)1 restates it verbatim).  N is a numeric-DISPLAY leaf under a group
      *> REDEFINED as PIC X(3), which is how content that is not digits reaches a numeric item at all.
      *> THE TWO EXEMPTIONS ARE ASYMMETRIC WITH RULE 3's FOUR, and both halves are pinned here: a CLASS condition
      *> (L9) is exempt and answers false, while a SIGN condition (L10) is NOT - rule 3 exempts one for a float
      *> operand (8.8.4.7.4 GR2 gives a NaN sign test a defined answer) and rule 2 grants no such dash.
      *> Every raise is fatal (Table 13), so the USE declarative's RESUME AT NEXT STATEMENT abandons the rest of
      *> the raising statement: an ADD leaves N unchanged, an IF prints neither branch, a DISPLAY prints nothing.
      *> L12 is the table SORT, and it pins something a raise site alone does not give you.  14.9.40.4 GR8 makes a
      *> key comparison follow the relation-condition rules, so referencing an invalid numeric key is rule 2 like
      *> any other reference - but the comparison runs inside a COMPARER the framework hands to its array sort,
      *> and that sort CATCHES anything a comparer throws and re-throws it as a .NET InvalidOperationException on
      *> the assumption that a throwing comparer is an inconsistent one.  A COBOL comparer is not.  Wrapped, the
      *> fatal never matched the statement guard and the run unit died unhandled instead of running this very
      *> declarative; CobolTable.Sorted undoes the wrapper at the one place a COBOL comparer meets the framework.
      *> The keys are planted by a whole-group MOVE, which 14.9.25.4 GR4 performs "without consideration for the
      *> individual elementary items" - the ordinary way content that is not digits reaches a numeric item.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB230SWEEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 N PIC 9(3).
       01 XR REDEFINES G PIC X(3).
       01 R PIC 9(5).
       01 SRC PIC X(9) VALUE "003AB1002".
       01 TBL.
          05 ELT OCCURS 3 TIMES ASCENDING KEY IS KY INDEXED BY IX.
             10 KY PIC 9(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       H-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE 0 TO R.
           MOVE "AB1" TO XR.
           DISPLAY "L1 ADD".
           ADD 1 TO N.
           DISPLAY "L2 COMPUTE".
           COMPUTE R = N + 1.
           DISPLAY "   R=" R.
           DISPLAY "L3 SUBTRACT".
           SUBTRACT 1 FROM N.
           DISPLAY "L4 MULTIPLY".
           MULTIPLY N BY 2 GIVING R.
           DISPLAY "   R=" R.
           DISPLAY "L5 DIVIDE".
           DIVIDE N INTO 100 GIVING R.
           DISPLAY "   R=" R.
           DISPLAY "L6 relation".
           IF N > 5
               DISPLAY "   gt"
           ELSE
               DISPLAY "   ngt"
           END-IF.
           DISPLAY "L7 DISPLAY".
           DISPLAY "   [" N "]".
           DISPLAY "L8 MOVE".
           MOVE N TO R.
           DISPLAY "   R=" R.
           DISPLAY "L9 class condition (exempt)".
           IF N IS NUMERIC
               DISPLAY "   numeric"
           ELSE
               DISPLAY "   not numeric"
           END-IF.
           DISPLAY "L10 sign condition (not exempt)".
           IF N IS POSITIVE
               DISPLAY "   pos"
           ELSE
               DISPLAY "   npos"
           END-IF.
           DISPLAY "L11 compatible content".
           MOVE 42 TO N.
           ADD 1 TO N.
           DISPLAY "   [" N "]".
           DISPLAY "L12 table SORT key (through the framework comparer)".
           MOVE SRC TO TBL.
           SORT ELT ON ASCENDING KEY KY.
           DISPLAY "   sorted".
           STOP RUN.
*>--- test
*> id: pb835_numvalc_locale_grouping
*> rules: [GR-14.6.13.2-4, AR-15.68.3-5, RV-15.94.4-1]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB835 - LC_MONETARY mon_grouping is ENFORCED, not only mon_thousands_sep's identity.
      *> ISO 15.68.3 r5b.6: "Argument-1 may contain one or more grouping separators in accordance with
      *> locale fields mon_thousands_sep and mon_grouping" (8.2.2: mon_grouping = "size of each group of
      *> digits"); 15.94.3 r1 imports the rule into TEST-NUMVAL-C; 15.94.4 r1 b) reports the first character
      *> in error, r1 c) LENGTH+1 for valid-but-incomplete content. DETERMINATION (CONFORMANCE.md A.4.9): no
      *> separator at all is admitted (r5b.6 "may"); once one appears, EVERY mon_grouping position carries one.
      *> The reported position is the first character no grouped completion admits (the scan's existing
      *> longest-admissible-prefix reading of r1 b). Hand-derived expectations:
      *>   US = en-US, mon_grouping 3 repeating:
      *>     "1,234,567.89" 0 (value 1234567.89) | "1234567.89" 0 (no separator)
      *>     "12,34.5"  6 - "12,34" can still become "12,345"; the '.' ends the group short
      *>     "1234,567" 5 - a leftmost run of 4 can never precede a separator
      *>     "1,2345"   6 - the 5th digit overfills a 3-digit group | "1,23" 5 - incomplete: r1 c)
      *>   IND = en-IN, mon_grouping 3 then 2 repeating (the POSIX last-element repetition):
      *>     "12,34,567.00" 0 (value 1234567) | "1,234.00" 0 | "1,234,567.00" 6 - the second group is 2 wide
      *>   E = PIC $9999999 LOCALE US SIZE 12: 14.6.13.2 r4 - a de-edit accepts only a possible editing
      *>     result, and 13.18.40.5 r12 places the separators by mon_grouping: "  $1,234,567" de-edits to
      *>     1234567; "  $12,34,567" and "    $1234567" are EC-DATA-INCOMPATIBLE.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB835NG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US"
           LOCALE IND IS "en-IN".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 E PIC $9999999 LOCALE IS US SIZE IS 12.
       01 GX REDEFINES G PIC X(12).
       01 R PIC S9(9)V99.
       01 N PIC S9(9).
       01 T PIC 9(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       H-P.
           DISPLAY "  INCOMPATIBLE".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION TEST-NUMVAL-C("1,234,567.89" LOCALE US) TO T
           DISPLAY "US GROUPED " T
           COMPUTE R = FUNCTION NUMVAL-C("1,234,567.89" LOCALE US)
           IF R = 1234567.89 DISPLAY "US VALUE OK" ELSE DISPLAY "US VALUE BAD " R END-IF
           MOVE FUNCTION TEST-NUMVAL-C("1234567.89" LOCALE US) TO T
           DISPLAY "US UNGROUPED " T
           MOVE FUNCTION TEST-NUMVAL-C("12,34.5" LOCALE US) TO T
           DISPLAY "US SHORT " T
           MOVE FUNCTION TEST-NUMVAL-C("1234,567" LOCALE US) TO T
           DISPLAY "US WIDE LEAD " T
           MOVE FUNCTION TEST-NUMVAL-C("1,2345" LOCALE US) TO T
           DISPLAY "US OVERFULL " T
           MOVE FUNCTION TEST-NUMVAL-C("1,23" LOCALE US) TO T
           DISPLAY "US INCOMPLETE " T
           MOVE FUNCTION TEST-NUMVAL-C("12,34,567.00" LOCALE IND) TO T
           DISPLAY "IN GROUPED " T
           COMPUTE R = FUNCTION NUMVAL-C("12,34,567.00" LOCALE IND)
           IF R = 1234567 DISPLAY "IN VALUE OK" ELSE DISPLAY "IN VALUE BAD " R END-IF
           MOVE FUNCTION TEST-NUMVAL-C("1,234.00" LOCALE IND) TO T
           DISPLAY "IN FIRST GROUP " T
           MOVE FUNCTION TEST-NUMVAL-C("1,234,567.00" LOCALE IND) TO T
           DISPLAY "IN THREES " T
           MOVE 1234567 TO E
           DISPLAY "EDIT [" GX "]"
           MOVE 0 TO N
           MOVE E TO N
           IF N = 1234567 DISPLAY "DEEDIT OK" ELSE DISPLAY "DEEDIT BAD " N END-IF
           MOVE "  $12,34,567" TO GX
           DISPLAY "DEEDIT MISPLACED"
           MOVE E TO N
           MOVE "    $1234567" TO GX
           DISPLAY "DEEDIT UNGROUPED"
           MOVE E TO N
           STOP RUN.
*>--- test
*> id: pb66_float_edited_algebraic_and_checking
*> rules: [GR-14.6.13.2-4, GR-14.9.25.4-5, GR-14.9.25.4-6, RV-15.43.4-1, RV-15.58.4-1]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> PB66 - HIGHEST-ALGEBRAIC / LOWEST-ALGEBRAIC of a floating-point numeric-edited argument (15.43.4 r1 /
      *> 15.58.4 r1: the value farthest from zero the data description permits - an all-nines significand at the
      *> maximum exponent, negative for LOWEST of a signed picture; LOWEST of an unsigned picture is zero, 15.58.4
      *> r2), and the two exception conditions the form raises under checking: EC-DATA-OVERFLOW (14.9.25.4 GR6
      *> item 4a - the value is farther from zero than the picture permits; a fatal exception, here handled by a
      *> USE declarative + RESUME, the receiver unchanged) and EC-DATA-INCOMPATIBLE (14.6.13.2 rule 4 - a
      *> de-editing MOVE from content that is not a possible result of editing into the picture; the content is
      *> planted through a REDEFINES). Rule 4 reaches the FIXED-POINT numeric-edited sender too: under checking the
      *> de-edit verifies the image is an editing result (Format of the de-edited value reproduces it - Format is the
      *> one editor), so " 12.50" / a BLANK WHEN ZERO all-spaces zero pass and "AB.CDE" raises.
       >>TURN EC-DATA-OVERFLOW EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB66FA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC -9.9(5)E+99.
       01 E3 PIC 9.99E+9.
       01 U1 PIC 9.9(3)E+99.
       01 G.
          05 E4 PIC 9.99E+9.
       01 XR REDEFINES G PIC X(7).
       01 G2.
          05 NE2 PIC ZZ9.99.
       01 XR2 REDEFINES G2 PIC X(6).
       01 NB PIC ZZ9.99 BLANK WHEN ZERO.
       01 N2 PIC S9(5)V9(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-OVERFLOW EC-DATA-INCOMPATIBLE.
       H-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION HIGHEST-ALGEBRAIC(E1) TO E1
           DISPLAY "HIGHEST(E1) [" E1 "]".
           MOVE FUNCTION LOWEST-ALGEBRAIC(E1) TO E1
           DISPLAY "LOWEST(E1)  [" E1 "]".
           MOVE FUNCTION HIGHEST-ALGEBRAIC(E3) TO E3
           DISPLAY "HIGHEST(E3) [" E3 "]".
           MOVE FUNCTION LOWEST-ALGEBRAIC(E3) TO E3
           DISPLAY "LOWEST(E3)  [" E3 "]".
           MOVE FUNCTION LOWEST-ALGEBRAIC(U1) TO U1
           DISPLAY "LOWEST(U1)  [" U1 "]".
           MOVE 999 TO E3
           MOVE 1.0E+10 TO E3
           DISPLAY "after overflow [" E3 "] (unchanged)".
           MOVE 1.0E-12 TO E3
           DISPLAY "after underflow [" E3 "] (zero, no exception)".
           MOVE "1.23E+X" TO XR
           MOVE E4 TO N2
           DISPLAY "after incompatible [" N2 "] (unchanged)".
           MOVE 12.5 TO NE2
           MOVE NE2 TO N2
           DISPLAY "fixed de-edit [" N2 "] from [" NE2 "]".
           MOVE 0 TO NB
           MOVE NB TO N2
           DISPLAY "blank-when-zero de-edit [" N2 "] from [" NB "]".
           MOVE "AB.CDE" TO XR2
           MOVE NE2 TO N2
           DISPLAY "after fixed incompatible [" N2 "] (unchanged)".
           STOP RUN.
*>--- test
*> id: pb1118_dyn_length_agreement
*> rules: [GR-14.6.13.2-5]
*> accept: [2014]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1118 - ISO 14.6.13.2 rule 5: "When the internal format of a dynamic-length
      *> elementary item is not correctly formed or does not agree with the corresponding DYNAMIC
      *> LENGTH clause an EC-DATA-INCOMPATIBLE exception condition is set to exist." The caller's D
      *> (LIMIT 10) holds 8 characters; the callee describes the same storage (14.2.3 GR8, "as if the
      *> formal parameter occupies the same storage area as the argument") as F with LIMIT 4, so the
      *> content does not agree with THAT clause and the sending reference in MOVE F TO W4 sets the
      *> fatal condition: the declarative runs and RESUME AT NEXT STATEMENT leaves W4 unchanged.
      *> A1/A2: 8 characters, checked -> HANDLED, W4 [....].
      *> B:     2 characters agree with LIMIT 4 -> no condition, W4 [AB  ].
      *> C:     the EXTERNAL record E is LIMIT 10 here and LIMIT 4 in P1118B: the same agreement.
      *> D:     P1118C is compiled with checking OFF: the condition does not exist (14.6.13.1.1) and
      *>        the statement completes with the content it found - W4 [ABCD].
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1118A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH LIMIT 10.
       01 E EXTERNAL.
          05 EH PIC X(2).
          05 DX PIC X DYNAMIC LENGTH LIMIT 10.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDEFGH" TO D.
           MOVE "AB" TO DX.
           CALL "P1118B" USING D.
           MOVE "AB" TO D.
           CALL "P1118B" USING D.
           MOVE "ABCDEFGH" TO D.
           MOVE "ABCDEFGHIJ" TO DX.
           CALL "P1118B" USING D.
           MOVE "ABCDEFGH" TO D.
           CALL "P1118C" USING D.
           DISPLAY "MAIN-AFTER".
           STOP RUN.
       END PROGRAM P1118A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1118B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W4 PIC X(4).
       01 E EXTERNAL.
          05 EH PIC X(2).
          05 DX PIC X DYNAMIC LENGTH LIMIT 4.
       LINKAGE SECTION.
       01 F PIC X DYNAMIC LENGTH LIMIT 4.
       PROCEDURE DIVISION USING F.
       DECLARATIVES.
       DI SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       DI-1.
           DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-B.
           MOVE "...." TO W4.
           MOVE F TO W4.
           DISPLAY "W4 [" W4 "]".
           MOVE "...." TO W4.
           MOVE DX TO W4.
           DISPLAY "EX [" W4 "]".
           GOBACK.
       END PROGRAM P1118B.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1118C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W4 PIC X(4).
       LINKAGE SECTION.
       01 F PIC X DYNAMIC LENGTH LIMIT 4.
       PROCEDURE DIVISION USING F.
       MAIN-C.
           MOVE "...." TO W4.
           MOVE F TO W4.
           DISPLAY "UNCHECKED W4 [" W4 "]".
           GOBACK.
       END PROGRAM P1118C.
*>--- test
*> id: pb1042_dyn_table_agreement
*> rules: [GR-14.6.13.2-6]
*> accept: [2014]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1042 - ISO 14.6.13.2 rule 6: "When the internal format of a dynamic-capacity
      *> table, as defined by the implementor, is not correctly formed or does not agree with the
      *> corresponding OCCURS clause an EC-DATA-INCOMPATIBLE exception condition is set to exist."
      *> A dynamic-capacity table in an EXTERNAL record (8.5.1.9.1 3)) is the one table read through
      *> a description other than the one that built it (13.18.22.4 GR1): PB1042GA builds GT with
      *> 2-character elements and capacity 2.
      *> B: PB1042GB describes GT with 3-character elements -> HANDLED, the MOVE does not complete.
      *> C: PB1042GC describes GT with FROM 3, above the current capacity 2 -> HANDLED.
      *> D: PB1042GD describes GT as PB1042GA does -> no condition, W [CD  ].
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1042GA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PB1042XG EXTERNAL.
          05 GH PIC X(2).
          05 GT PIC X(2) OCCURS DYNAMIC CAPACITY IN GC.
       PROCEDURE DIVISION.
           MOVE "AB" TO GT(1)
           MOVE "CD" TO GT(2)
           CALL "PB1042GB"
           CALL "PB1042GC"
           CALL "PB1042GD"
           DISPLAY "MAIN-AFTER " GC
           STOP RUN.
       END PROGRAM PB1042GA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1042GB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       01 PB1042XG EXTERNAL.
          05 GH PIC X(2).
          05 GT PIC X(3) OCCURS DYNAMIC CAPACITY IN GC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DI SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       DI-1.
           DISPLAY "B HANDLED " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-B.
           MOVE "...." TO W
           MOVE GT(1) TO W
           DISPLAY "B [" W "]"
           GOBACK.
       END PROGRAM PB1042GB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1042GC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       01 PB1042XG EXTERNAL.
          05 GH PIC X(2).
          05 GT PIC X(2) OCCURS DYNAMIC CAPACITY IN GC FROM 3.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DI SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       DI-1.
           DISPLAY "C HANDLED " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-C.
           MOVE "...." TO W
           MOVE GT(2) TO W
           DISPLAY "C [" W "]"
           GOBACK.
       END PROGRAM PB1042GC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1042GD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       01 PB1042XG EXTERNAL.
          05 GH PIC X(2).
          05 GT PIC X(2) OCCURS DYNAMIC CAPACITY IN GC.
       PROCEDURE DIVISION.
           MOVE "...." TO W
           MOVE GT(2) TO W
           DISPLAY "D [" W "]"
           GOBACK.
       END PROGRAM PB1042GD.
*>--- test
*> id: pb6017_dyn_table_external_2023
*> rules: [GR-14.6.13.2-6]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB6017 - ISO 14.6.13.2 rule 6: "When the internal format of a dynamic-capacity
      *> table, as defined by the implementor, is not correctly formed or does not agree with the
      *> corresponding OCCURS clause an EC-DATA-INCOMPATIBLE exception condition is set to exist."
      *> A dynamic-capacity table in an EXTERNAL record (8.5.1.9.1 3)) is the one table read through
      *> a description other than the one that built it (13.18.22.4 GR1): PB6017GA builds GT with
      *> 2-character elements and capacity 2.
      *> At 2023 EC-EXTERNAL-FORMAT-CONFLICT is checked too (13.18.22.4 GR6, "the records shall define the same number of bytes"):
      *> a record holding a dynamic-capacity table defines no fixed number of bytes, so that rule does not reach the
      *> disagreement and the CALLs complete; the table's own rule above is the one that applies. Were FORMAT-CONFLICT raised at the
      *> CALL, PB6017GA (no declarative) would end the run and B, C and D would never print.
      *> B: PB6017GB describes GT with 3-character elements -> HANDLED, the MOVE does not complete.
      *> C: PB6017GC describes GT with FROM 3, above the current capacity 2 -> HANDLED.
      *> D: PB6017GD describes GT as PB6017GA does -> no condition, W [CD  ].
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6017GA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PB6017XG EXTERNAL.
          05 GH PIC X(2).
          05 GT PIC X(2) OCCURS DYNAMIC CAPACITY IN GC.
       PROCEDURE DIVISION.
           MOVE "AB" TO GT(1)
           MOVE "CD" TO GT(2)
           CALL "PB6017GB"
           CALL "PB6017GC"
           CALL "PB6017GD"
           DISPLAY "MAIN-AFTER " GC
           STOP RUN.
       END PROGRAM PB6017GA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6017GB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       01 PB6017XG EXTERNAL.
          05 GH PIC X(2).
          05 GT PIC X(3) OCCURS DYNAMIC CAPACITY IN GC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DI SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       DI-1.
           DISPLAY "B HANDLED " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-B.
           MOVE "...." TO W
           MOVE GT(1) TO W
           DISPLAY "B [" W "]"
           GOBACK.
       END PROGRAM PB6017GB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6017GC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       01 PB6017XG EXTERNAL.
          05 GH PIC X(2).
          05 GT PIC X(2) OCCURS DYNAMIC CAPACITY IN GC FROM 3.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DI SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       DI-1.
           DISPLAY "C HANDLED " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-C.
           MOVE "...." TO W
           MOVE GT(2) TO W
           DISPLAY "C [" W "]"
           GOBACK.
       END PROGRAM PB6017GC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6017GD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       01 PB6017XG EXTERNAL.
          05 GH PIC X(2).
          05 GT PIC X(2) OCCURS DYNAMIC CAPACITY IN GC.
       PROCEDURE DIVISION.
           MOVE "...." TO W
           MOVE GT(2) TO W
           DISPLAY "D [" W "]"
           GOBACK.
       END PROGRAM PB6017GD.
