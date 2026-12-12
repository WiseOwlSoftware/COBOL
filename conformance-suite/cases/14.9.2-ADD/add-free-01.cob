*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb134-add-no-phrase
*> rules: [FMT-14.9.2.2]
*> portable: unverified
*>---
      *> kb/Work PB134 second pass - the remaining non-format shapes (COBOL1689): no ADD/SUBTRACT
      *> format prints operands with both phrases absent; DIVIDE's REMAINDER formats print GIVING with
      *> exactly ONE quotient (14.9.12.2 Formats 4-5 / SR6). Each was a RUNTIME loud before.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB134N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4).
       01 B PIC 9(4).
       01 C PIC 9(4).
       01 D PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           ADD A B.
           STOP RUN.
*>--- test
*> id: pb134-add-to-literal-f1
*> rules: [FMT-14.9.2.2]
*> portable: unverified
*>---
      *> kb/Work PB134 - the ONE Format-2/Format-1 arithmetic operand discipline (COBOL1689): the
      *> GIVING forms print ONE sending operand with no ROUNDED; the non-GIVING forms print receiving
      *> identifiers only; every BY form of DIVIDE prints GIVING. The old binders silently dropped the
      *> extra operands / the ROUNDED, or crashed (DIVIDE's targets.Max on empty receivers).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB134N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4).
       01 B PIC 9(4).
       01 C PIC 9(4).
       01 D PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO 2.
           STOP RUN.
*>--- test
*> id: pb6096-add-corr-two-receivers
*> rules: [FMT-14.9.2.2, 1985-FMT-VI.6.6.2]
*> portable: unverified
*>---
*> kb/Work PB6096. §2023:14.9.2.2 Format 3 and §1985:VI.6.6.2 print exactly ONE receiving identifier after TO (no ellipsis follows it),
*> so a second receiver is refused at every edition. WHAT THIS PINS: the refusal says ADD CORRESPONDING names exactly
*> one receiving item (COBOL2269), not 'A period may be missing' (COBOL0307) about the previous sentence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6096AD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05 F1 PIC 9(3).
       01  G2.
           05 F1 PIC 9(3).
       01  G3.
           05 F1 PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           ADD CORR G1 TO G2 G3.
           STOP RUN.
*>--- test
*> id: pb6113-add-no-receiver
*> rules: [FMT-14.9.2.2, 1985-FMT-VI.6.6.2]
*> portable: unverified
*>---
*> kb/Work PB6113. §2023:14.9.2.2 Format 1 prints '... TO { identifier-2 [ rounded-phrase ] } ...' with the receiving operand in
*> unbracketed braces, and §1985:VI.6.6.2 prints it the same way. This ADD ends at the separator period right after TO, so it
*> lacks its receiver and is refused at every edition. WHAT THIS PINS: the refusal names the ADD statement and the operand it
*> still needs (COBOL5506, 'ends the ADD statement where an operand is still due'), not the bare COBOL0001 "unexpected '.'".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6113AD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 TO.
           STOP RUN.
*>--- test
*> id: pb45_function_in_sending_operands
*> rules: [GR-14.9.2.4-1, GR-14.9.2.4-2, GR-14.9.12.4-5, FMT-14.9.2.2, GR-14.9.12.4-2]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> ISO 8.4.3.1.2 Format 1 - A FUNCTION-IDENTIFIER IS AN IDENTIFIER, so it is
      *> admissible wherever a general format writes `identifier-n | literal-n` in a
      *> SENDING role (fix-queue PB45). 8.4.3.2.3 SR1 bars it only as a RECEIVING
      *> operand, which is why every receiving position below is a plain data item.
      *>
      *> IT WAS A PARSE ERROR ACROSS THE WHOLE ARITHMETIC FAMILY. The grammar wrote
      *> the sending operand FOUR TIMES - addOperand / subtractOperand /
      *> multiplyOperand / divideOperand, each `dataReference | literal` - and all
      *> four omitted functionCall, while COMPUTE accepted it because its RHS is an
      *> arithmeticExpression. One rule written down four times, wrong in all four.
      *> INSPECT's inspectChar was a fifth copy with the same omission.
      *>
      *> ⚠ EVERY LINE BELOW CHECKS THE VALUE, NOT MERELY THAT IT COMPILED. Making
      *> the grammar accept the operand was HALF the fix: the binder's operand-
      *> wrapper walk had no functionCall arm, so it descended INTO the call and
      *> bound the ARGUMENT - `ADD FUNCTION SQRT(W-Z) TO W-R` with W-Z = 4 added
      *> FOUR instead of TWO. It compiled and printed a plausible number. Only
      *> comparing against the spec-derived answer caught it.
      *>
      *> FUNCTION SQRT(4) = 2 throughout.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB45SENDOPS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-Z  PIC 9(4) VALUE 4.
       01 W-Q  PIC 9(4) VALUE 9.
       01 W-R  PIC 9(4) VALUE 0.
       01 W-U  PIC X(9) VALUE "ABABAB   ".
       01 W-V  PIC X(9) VALUE "ABABAB   ".
       01 W-P  PIC X(2) VALUE "ab".
       01 W-N  PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
      *> ADD - both formats (14.9.2.2 Format 1 and 2).
           MOVE 1 TO W-R.
           ADD FUNCTION SQRT(W-Z) TO W-R.
           DISPLAY "ADD-TO=" W-R.
           ADD FUNCTION SQRT(W-Z) TO W-Q GIVING W-R.
           DISPLAY "ADD-GIVING=" W-R.
      *> SUBTRACT (14.9.44.2): 9 - 2 = 7.
           SUBTRACT FUNCTION SQRT(W-Z) FROM W-Q GIVING W-R.
           DISPLAY "SUB-GIVING=" W-R.
      *> MULTIPLY (14.9.26.2): 2 * 9 = 18.
           MULTIPLY FUNCTION SQRT(W-Z) BY W-Q GIVING W-R.
           DISPLAY "MUL-GIVING=" W-R.
      *> DIVIDE, both operand positions (14.9.10.2): 9 / 2 = 4 (truncated).
           DIVIDE FUNCTION SQRT(W-Z) INTO W-Q GIVING W-R.
           DISPLAY "DIV-INTO=" W-R.
           DIVIDE W-Q BY FUNCTION SQRT(W-Z) GIVING W-R.
           DISPLAY "DIV-BY=" W-R.
      *> COMPUTE - the one that ALWAYS worked, kept as the control that proves the
      *> change did not disturb the arithmeticExpression path.
           COMPUTE W-R = FUNCTION SQRT(W-Z).
           DISPLAY "COMPUTE=" W-R.
      *> INSPECT TALLYING (14.9.22.2): UPPER-CASE("ab") = "AB", 3 occurrences.
           INSPECT W-U TALLYING W-N FOR ALL FUNCTION UPPER-CASE(W-P).
           DISPLAY "INSPECT-TALLY=" W-N.
      *> INSPECT REPLACING - the same operand rule on both sides of BY.
           INSPECT W-V REPLACING ALL FUNCTION UPPER-CASE(W-P) BY "xy".
           DISPLAY "INSPECT-REPL=[" W-V "]".
           GOBACK.
END PROGRAM PB45SENDOPS.
*>--- test
*> id: pb230_incompatible_corresponding
*> rules: [GR-14.9.2.4-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB230 - ISO 14.7.6 last paragraph: "For any statement with the CORRESPONDING phrase, if any of the
      *> implied statements would set the EC-DATA-INCOMPATIBLE exception condition to exist, the
      *> EC-DATA-INCOMPATIBLE exception condition is set to exist after all of the implied statements are
      *> completed."  The condition is AGGREGATED, not raised where it arises - which matters because
      *> EC-DATA-INCOMPATIBLE is fatal (Table 13), so raising it at the first offending pair would abandon every
      *> pair to its right, and 14.7.6 says the implied statements complete first.  It is the same discipline the
      *> clause's SIZE ERROR paragraph gets ("the imperative-statement in the SIZE ERROR phrase is executed after
      *> all of the implied statements are completed").
      *> G1's leaves are numeric-DISPLAY leaves under a group REDEFINED as PIC X(9), so planting "0Q1002003"
      *> makes A of G1 hold "0Q1" - not digits, so 8.8.4.4.4 GR3 n)1.a's numeric class condition is false for it -
      *> while B ("002") and C ("003") are valid.  ADD CORRESPONDING must therefore still add ALL THREE pairs and
      *> raise once at the end: the offending pair's result is undefined (14.6.13.2 rule 2), and this compiler's
      *> documented deterministic decode contributes no digit for a non-digit position, so A2 = 0 + 01 = 00001.
      *> The MOVE CORRESPONDING leg pins the same sentence for a non-arithmetic CORRESPONDING statement ("for ANY
      *> statement with the CORRESPONDING phrase"): every pair moves, then the one condition is set.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB230CORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A PIC 9(3).
          05 B PIC 9(3).
          05 C PIC 9(3).
       01 X1 REDEFINES G1 PIC X(9).
       01 G2.
          05 A PIC 9(5).
          05 B PIC 9(5).
          05 C PIC 9(5).
       01 G3.
          05 A PIC 9(5).
          05 B PIC 9(5).
          05 C PIC 9(5).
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
           MOVE ZERO TO A OF G2 B OF G2 C OF G2.
           MOVE ZERO TO A OF G3 B OF G3 C OF G3.
           MOVE "0Q1002003" TO X1.
           DISPLAY "L1 ADD CORRESPONDING".
           ADD CORRESPONDING G1 TO G2.
           DISPLAY "   A2=" A OF G2 " B2=" B OF G2 " C2=" C OF G2.
           DISPLAY "L2 MOVE CORRESPONDING".
           MOVE CORRESPONDING G1 TO G3.
           DISPLAY "   A3=" A OF G3 " B3=" B OF G3 " C3=" C OF G3.
           DISPLAY "L3 all pairs compatible".
           MOVE "001002003" TO X1.
           ADD CORRESPONDING G1 TO G2.
           DISPLAY "   A2=" A OF G2 " B2=" B OF G2 " C2=" C OF G2.
           GOBACK.
END PROGRAM PB230CORR.
*>--- test
*> id: ca6_binary_operand_composite
*> rules: [SR-14.9.2.3-1, GR-14.9.2.4-1, GR-14.9.2.4-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> CA6 (CONFORMANCE-FIX-QUEUE): a data item of usage BINARY-CHAR/-SHORT/-LONG/-DOUBLE is EXCLUDED from the
      *> composite of operands (ISO 14.7.7 rule 2b) — the composite is then over the OTHER operands, still capped at
      *> 31. BL is BINARY-DOUBLE, so the composite is just F (11 + 13 = 24 digits) <= 31 -> the ADD is LEGAL.
      *> Pre-fix BL was superimposed (BinaryItem DOUBLE unsigned = 20 integer digits) -> a 33-digit composite -> a
      *> spurious COBOL0805 rejection. Runtime: F = 3 + 5 = 8 -> PIC 9(11)V9(13) -> 000000000080000000000000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CA6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BL USAGE BINARY-DOUBLE UNSIGNED VALUE 5.
       01 F  PIC 9(11)V9(13) VALUE 3.
       PROCEDURE DIVISION.
           ADD BL TO F.
           DISPLAY F.
           GOBACK.
END PROGRAM CA6.
*>--- test
*> id: ca4_giving_composite
*> rules: [SR-14.9.2.3-1, SR-14.9.2.3-4, GR-14.9.2.4-2, SR-14.9.44.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> CA4 (CONFORMANCE-FIX-QUEUE): the ADD/SUBTRACT Format-2 composite of operands EXCLUDES the data items that
      *> follow GIVING (ISO 13.18.63... 14.9.2.3 SR1b / 14.9.44.3 SR1b; the superimposition rule 14.7.7 rule 2).
      *> A and B are 25 integer digits (composite 25 <= 31) so both statements are LEGAL; pre-fix the wide GIVING
      *> receiver C (6 int + 10 frac) was wrongly superimposed, giving a 35-digit composite and a spurious
      *> COBOL0805 rejection. Runtime: 1+2 = 3 and 5-2 = 3, each stored in PIC 9(6)V9(10) -> 0000030000000000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CA4ADD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(25) VALUE 1.
       01 B PIC 9(25) VALUE 2.
       01 D PIC 9(25) VALUE 5.
       01 C PIC 9(6)V9(10).
       PROCEDURE DIVISION.
           ADD A B GIVING C.
           DISPLAY C.
           SUBTRACT B FROM D GIVING C.
           DISPLAY C.
           GOBACK.
END PROGRAM CA4ADD.
*>--- test
*> id: pb128-add-edited-in-place
*> rules: [SR-14.9.2.3-2]
*> portable: unverified
*>---
      *> ISO 14.9.2.3 SR2: ADD's in-place TO receivers shall reference NUMERIC data items - SR4 grants
      *> numeric-edited to the GIVING identifier-3 ONLY. ADD 1 TO ZZZ9 bound clean and stored through the
      *> EditMask arm with no diagnostic (kb/Work PB128; batch 8's SR-14.9.2.3-2 find).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB128NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO ED
           STOP RUN.
*>--- test
*> id: corresponding_rounded_mode
*> rules: [SR-14.9.2.3-5, SR-14.9.2.3-6, GR-14.9.2.4-3, GR-14.9.2.4-5, FMT-14.9.2.2]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO §2023:14.7.4 + §2023:14.9.2/§2023:14.9.44 — ROUNDED MODE on ADD/SUBTRACT CORRESPONDING. The mode applies
      *> uniformly to every corresponding pair. 1.25 -> 1.2 (TRUNCATION) vs 1.3 (NEAREST-AWAY-FROM-ZERO).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORRMODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC.
          05 P PIC 9V99 VALUE 1.25.
          05 Q PIC 9V99 VALUE 1.21.
       01 DST.
          05 P PIC 9V9 VALUE 0.
          05 Q PIC 9V9 VALUE 0.
       01 EP PIC 9.9.
       01 EQ PIC 9.9.
       PROCEDURE DIVISION.
       MAIN.
           ADD CORRESPONDING SRC TO DST ROUNDED MODE IS TRUNCATION.
           MOVE P OF DST TO EP. MOVE Q OF DST TO EQ.
           DISPLAY "TRUNC P=" EP " Q=" EQ.
           MOVE 0 TO P OF DST. MOVE 0 TO Q OF DST.
           ADD CORRESPONDING SRC TO DST
               ROUNDED MODE IS NEAREST-AWAY-FROM-ZERO.
           MOVE P OF DST TO EP. MOVE Q OF DST TO EQ.
           DISPLAY "NEAR  P=" EP " Q=" EQ.
           GOBACK.
END PROGRAM CORRMODE.
*>--- test
*> id: pb392-subtract-corresponding-bit-group
*> rules: [SR-14.9.2.3-6, SR-14.9.44.3-6]
*> portable: unverified
*>---
*> kb/Work PB392. ISO 1989:2023 14.9.44.3 SR6 - "Identifier-4 and identifier-5 shall be alphanumeric group
*> items, national group items, variable-length groups, or strongly-typed group items and shall not be
*> described with level-number 66" - names FOUR of the five group kinds, and a BIT group is the one it leaves
*> out: ISO 3.11 defines an alphanumeric group item as a "group item except for a bit group item, a national
*> group item, a strongly-typed group item, or a variable-length group item", so a GROUP-USAGE BIT group is in
*> none of SR6's four.
*>
*> ISO 14.7.6 rule 3 is WHY the rule leaves it out: "In an ADD or SUBTRACT statement, both of the data items
*> are numeric data items", and 13.18.29.4 GR1 b) makes a bit group "an elementary data item of usage bit and
*> class and category boolean", so no implied pair could ever correspond. Before this note the screen asked the
*> boolean DataItem.IsGroup and ADMITTED the statement, which then ran as a silent no-op.
*>
*> The edition band starts at 2002 because the GROUP-USAGE clause is a COBOL-2002 element (13.18.29); below it
*> the clause itself is gated and the program would be rejected for a different reason.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB392BITCORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC GROUP-USAGE BIT.
          05 P PIC 1(4).
       01 DST GROUP-USAGE BIT.
          05 P PIC 1(4).
       PROCEDURE DIVISION.
           SUBTRACT CORRESPONDING SRC FROM DST
           STOP RUN.
*>--- test
*> id: pb392_corresponding_group_kinds
*> rules: [SR-14.9.2.3-6, SR-14.9.44.3-6]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB392. The CORRESPONDING operand rule is a SET of group KINDS, and the three verbs name
      *> DIFFERENT sets - which is why this program is legal at every line and the bit-group SUBTRACT in
      *> conformance-suite/cases/14.9.2-ADD/pb392-subtract-corresponding-bit-group.cob is not.
      *>
      *> ISO 1989:2023 14.9.44.3 SR6 (and 14.9.2.3 SR6, word for word): "Identifier-4 and identifier-5 shall be
      *> alphanumeric group items, national group items, variable-length groups, or strongly-typed group items
      *> and shall not be described with level-number 66."  A NATIONAL group is in that set - 13.18.29.4 GR2
      *> gives it usage national - so ADD and SUBTRACT CORRESPONDING admit it.
      *>
      *> ISO 14.9.25.3 SR12 says only "Identifier-3 and identifier-4 shall specify group data items", and NOTE 5
      *> under 14.9.25.4 GR11 settles the two kinds the arithmetic verbs exclude: "For purposes of MOVE
      *> CORRESPONDING, bit group items and national group items are processed as group items, rather than as
      *> elementary items."  So MOVE CORRESPONDING over two BIT groups is legal and copies the namesake pair.
      *>
      *> EXPECTED VALUES, COMPUTED FROM THE RULES (never measured):
      *>   ALNUM - 14.9.44.4 GR5 makes the statement SUBTRACT P OF A1 FROM P OF A2, i.e. 3 - 10 = -7; the
      *>           receiver is unsigned PIC 9(3), so the unsigned-receiver rule of 14.9.25.4 GR6 stores the absolute value 007.
      *>   NATL  - the same rule over the national group's namesake Q: 2 - 7 = -5, stored as 005.
      *>   BIT   - 14.9.25.4 GR11 moves B1 OF BS to B1 OF BT, so BT's B1 holds BS's 1010.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB392CORRKINDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1.
          05 P PIC 9(3) VALUE 10.
       01 A2.
          05 P PIC 9(3) VALUE 3.
       01 N1 GROUP-USAGE NATIONAL.
          05 Q PIC 9(3) VALUE 7.
       01 N2 GROUP-USAGE NATIONAL.
          05 Q PIC 9(3) VALUE 2.
       01 BS GROUP-USAGE BIT.
          05 B1 PIC 1(4) VALUE B"1010".
       01 BT GROUP-USAGE BIT.
          05 B1 PIC 1(4) VALUE B"0000".
       PROCEDURE DIVISION.
           SUBTRACT CORRESPONDING A1 FROM A2
           DISPLAY "ALNUM P=" P OF A2
           SUBTRACT CORRESPONDING N1 FROM N2
           DISPLAY "NATL  Q=" Q OF N2
           MOVE CORRESPONDING BS TO BT
           DISPLAY "BIT   B=" B1 OF BT
           GOBACK.
END PROGRAM PB392CORRKINDS.
