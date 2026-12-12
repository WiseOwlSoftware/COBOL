*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1-substitute-boolean-argument1
*> rules: [AR-15.87.3-1]
*> portable: unverified
*>---
      *> ISO §2023:15.87.3 AR1 — a class-BOOLEAN argument-1. r1 admits "class alphabetic, alphanumeric, or national,
      *> or an alphanumeric or national literal"; §2023:8.5.2.1's Table 2 carries "| Boolean | Boolean |" as its own
      *> row and r1 does not name it, so a bit item is refused.
      *>   python scripts/spec/cite.py --check 15.87.3 "Argument-1 shall be an identifier that references a data
      *>   item or identifier that is class alphabetic, alphanumeric, or national, or an alphanumeric or national
      *>   literal."  ->  OK  §2023:15.87.3 AR1  (Argument rules)
      *>
      *> A SEPARATE ARM FROM THE NUMERIC SIBLING, which is why it is a separate witness: the class model reaches
      *> a bit item through its own PICTURE, not through the category table that keys the numeric case.
      *> §2023:13.18.60.4 GR5: "The USAGE BIT clause specifies that bits shall be used to represent a boolean data
      *> item. A data item described with USAGE BIT is a bit data item."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SUBNEGB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L1S-B4 PIC 1(4) USAGE BIT VALUE B"1010".
       01 L1S-R  PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION SUBSTITUTE(L1S-B4 "1" "0") TO L1S-R.
           STOP RUN.
*>--- test
*> id: l1-substitute-index-argument1
*> rules: [AR-15.87.3-1]
*> portable: unverified
*>---
      *> ISO §2023:15.87.3 AR1 — a class-INDEX DATA ITEM as argument-1. r1 admits "an identifier that references a
      *> data item or identifier that is class alphabetic, alphanumeric, or national, or an alphanumeric or
      *> national literal"; §2023:8.5.2.1's Table 2 — "Class and category relationships for elementary data items" —
      *> carries "| Index | Index |" as its own row, so a USAGE INDEX item is class index and is refused.
      *>   python scripts/spec/cite.py --check 15.87.3 "Argument-1 shall be an identifier that references a data
      *>   item or identifier that is class alphabetic, alphanumeric, or national, or an alphanumeric or national
      *>   literal."  ->  OK  §2023:15.87.3 AR1  (Argument rules)
      *>   python scripts/spec/cite.py --check 8.5.2.1 "Each data item and each literal has a class and a
      *>   category."  ->  OK  §2023:8.5.2.1  (General)
      *>
      *> THE THIRD ARM, and again a distinct code path: an index item is keyed by USAGE before the category
      *> table is consulted at all — the shape that once let FUNCTION INTEGER(index-item) silently compute the
      *> occurrence number (negative/intrinsic-index-argument, kb/Work R27). Written here so the SUBSTITUTE
      *> screen is witnessed on each of the three modelled exclusions rather than on whichever one was cheapest.
      *>
      *> ⛔ IT MUST BE THE INDEX **DATA ITEM**, NOT THE INDEX-**NAME** — and the first two drafts of this
      *> fixture got that wrong in two different ways. §2023:13.18.38.3 SR1a forbids OCCURS on a level-01 entry,
      *> which the first draft violated; the second draft fixed that by subordinating the table but still passed
      *> the INDEXED BY name L1S-IX to SUBSTITUTE, and §2023:13.18.38.3 SR7 (FORMATS 1, 2, AND 4) reads:
      *>       "7) Index-name-1 may be specified only in the following contexts:
      *>        — as a subscript;  — in the VARYING phrase of a PERFORM statement;
      *>        — in the VARYING phrase of a SEARCH statement;  — in the SET statement;
      *>        — as an operand in a relation condition."
      *> An intrinsic-function argument is none of those five, so an index-NAME there is illegal by SR7
      *> INDEPENDENTLY of §2023:15.87.3 AR1 — and WiseOwl COBOL enforces SR7 (COBOL1637), so the rejection was not
      *> attributable to the rule under test. §2023:15.87.3 AR1 screens DATA ITEMS, and Table 2 is headed "Class and
      *> category relationships for elementary data items", so the rule under test cannot even reach an
      *> index-name. Passing a `USAGE INDEX` item instead is the shape r1 governs, and it draws COBOL1627.
      *>   python scripts/spec/cite.py --check 13.18.38.3 "Index-name-1 may be specified only in the following
      *>   contexts"  ->  OK  §2023:13.18.38.3 SR7  (Syntax rules)
      *>
      *> ⛔ THE TABLE STAYS SUBORDINATE TO L1S-G. §2023:13.18.38.3 SR1 (ALL FORMATS): "The OCCURS clause shall not be
      *> specified in a data description entry that: a) Has a level-number of 01, 66, 77, or 88". WiseOwl COBOL does
      *> not enforce SR1 a) today (no level-01 OCCURS screen exists anywhere under src/), so an illegal level-01
      *> table would reach the class screen and "pass" — resting on a second, unrecorded conformance gap and
      *> changing meaning the day that gap is closed.
      *>   python scripts/spec/cite.py --check 13.18.38.3 "The OCCURS clause shall not be specified in a data
      *>   description entry that"  ->  OK  §2023:13.18.38.3 SR1  (Syntax rules)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SUBNEGI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L1S-G.
          05 L1S-T PIC X OCCURS 3 TIMES INDEXED BY L1S-IX.
       77 L1S-IDX USAGE INDEX.
       01 L1S-R PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           SET L1S-IX TO 2.
           SET L1S-IDX TO L1S-IX.
           MOVE FUNCTION SUBSTITUTE(L1S-IDX "A" "B") TO L1S-R.
           STOP RUN.
*>--- test
*> id: l1-substitute-numeric-argument1
*> rules: [AR-15.87.3-1]
*> portable: unverified
*>---
      *> ISO §2023:15.87.3 AR1 — "Argument-1 shall be an identifier that references a data item or identifier that is
      *> class alphabetic, alphanumeric, or national, or an alphanumeric or national literal."
      *>   python scripts/spec/cite.py --check 15.87.3 "Argument-1 shall be an identifier that references a data
      *>   item or identifier that is class alphabetic, alphanumeric, or national, or an alphanumeric or national
      *>   literal."  ->  OK  §2023:15.87.3 AR1  (Argument rules)
      *>
      *> A class-NUMERIC item is outside that list: §2023:8.5.2.1's Table 2 carries "| Numeric | Numeric |" as its own
      *> row, distinct from the Alphabetic, Alphanumeric and National rows, and r1 ENUMERATES the admitted
      *> classes rather than excluding any — so anything not named is refused.
      *>
      *> ⛔ NO FIXTURE HAD EVER FIRED r1's SCREEN. The SUBSTITUTE negatives in the corpus are r3's
      *> zero-length pair (pb58-subst-zero, pb58-subst-zero2), §2023:15.87.1's result-type case
      *> (pb15-substitute-national-result-to-an), r2's class-pairing case (pb118-substitute-tail-class) and
      *> §2023:15.87.2's keyword-order cases (pb124-substitute-*). The ADMITTED side is 2023/substitute (alphanumeric
      *> item), 2023/pb15_result_type_follows_argument (national item) and 2023/pb124_keyword_positions.
      *> SUBSTITUTE is COBOL-2023 (Annex E.3.3 item 30 — "FUNCTION SUBSTITUTE. The SUBSTITUTE intrinsic function
      *> has been added"), hence the single reject-at year: below 2023 the FUNCTION is gated, which is a
      *> different diagnostic and a different rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SUBNEGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L1S-N9 PIC 9(4) VALUE 1234.
       01 L1S-R  PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION SUBSTITUTE(L1S-N9 "2" "9") TO L1S-R.
           STOP RUN.
*>--- test
*> id: substitute
*> rules: [AR-15.87.3-1, RV-15.87.4-2, RV-15.87.4-3, RV-15.87.4-4, RV-15.87.4-5, FMT-15.87.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:15.87 SUBSTITUTE — argument-1 with each occurrence of argument-2 replaced by argument-3. Default is
      *> ALL occurrences; FIRST (rule 3.a) / LAST (rule 3.b) restrict to one; ANYCASE (rule 5) folds case; multiple
      *> argument-2/argument-3 pairs apply in one left-to-right pass (rules 3/4). S1 = "ABABAB", S2 = "CAT DOG".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTRSUBS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S1   PIC X(6)  VALUE "ABABAB".
       01 WS-S2   PIC X(7)  VALUE "CAT DOG".
       01 WS-CASE PIC X(4)  VALUE "aAaA".
       01 WS-R    PIC X(12).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION SUBSTITUTE(WS-S1 "A" "X") TO WS-R.
           DISPLAY "ALL=" WS-R.
           MOVE FUNCTION SUBSTITUTE(WS-S1 FIRST "A" "X") TO WS-R.
           DISPLAY "FIRST=" WS-R.
           MOVE FUNCTION SUBSTITUTE(WS-S1 LAST "A" "X") TO WS-R.
           DISPLAY "LAST=" WS-R.
           MOVE FUNCTION SUBSTITUTE(WS-CASE ANYCASE "a" "-") TO WS-R.
           DISPLAY "ANY=" WS-R.
           MOVE FUNCTION SUBSTITUTE(WS-S2 "CAT" "FISH" "DOG" "BIRD") TO WS-R.
           DISPLAY "MULTI=" WS-R.
           MOVE FUNCTION SUBSTITUTE(WS-S1 "AB" "WXYZ") TO WS-R.
           DISPLAY "GROW=" WS-R.
           GOBACK.
       END PROGRAM INTRSUBS.
*>--- test
*> id: pb118-substitute-tail-class
*> rules: [AR-15.87.3-2]
*> portable: unverified
*>---
      *> ISO 15.87.3 r2 - "When argument-1 is an identifier that is class alphanumeric ... argument-2 and
      *> argument-3 shall be identifiers or literals that are class alphanumeric" (the national twin likewise),
      *> and 15.87.2 repeats the { [ANYCASE][FIRST|LAST] argument-2 argument-3 } pair - so r2 governs EVERY
      *> pair. The SECOND pair here is national against an alphanumeric argument-1: COBOL1627 (kb/Work
      *> PB118 - the cross-argument screen stopped at the three DECLARED schema positions and the variadic tail
      *> bound clean).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB118SB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X3 PIC X(3) VALUE "ABC".
       01 R PIC X(10).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION SUBSTITUTE(X3 "A" "Z" N"B" N"Y") TO R
           STOP RUN.
*>--- test
*> id: pb247-subst-zero-arg1
*> rules: [AR-15.87.3-3]
*> portable: unverified
*>---
      *> kb/Work PB247 - ISO 15.87.3 r3's ARGUMENT-1 half: "Neither argument-1 nor argument-2 shall be of zero
      *> length". Both pre-existing r3 fixtures (negative/pb58-subst-zero, negative/pb58-subst-zero2) target an
      *> argument-2, so the argument-1 half - the schema's MinWidth(1) predicate on position 0, evaluated through
      *> PredicateViolation on BOTH of BindSubstitute's exits - rested on code reading alone. A zero-length
      *> alphanumeric literal is a STATIC width, so this is the predicate's own reachable case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGSUBSTZEROA1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A20   PIC X(20).
       PROCEDURE DIVISION.
           MOVE FUNCTION SUBSTITUTE("" "A" "B") TO A20.
           STOP RUN.
*>--- test
*> id: pb247-subst-zero-flat
*> rules: [AR-15.87.3-3]
*> portable: unverified
*>---
      *> kb/Work PB247 - ISO 15.87.3 r3: "Neither argument-1 nor argument-2 shall be of zero length", on the
      *> table(ALL) bind path. The operand list here is [ "aXbXc", "", "Q", SB2(ALL) ]: the zero-length literal
      *> is pair 1's ARGUMENT-2 and its position is decided entirely before the enumeration is reached, so r3
      *> is decidable at compile time. BindSubstitute returned inside its `if (flat)` block, which sat ABOVE the
      *> odd-position r3 walk, so the whole rule went unenforced the moment any operand was an enumeration -
      *> the two-arm dispatch with one arm fixed. The walk now runs on both exits and advances by each operand's
      *> STATIC element count, stopping only where the run-time count makes the pair role genuinely unknowable.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGSUBSTZEROFLAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SB2-T.
          05 SB2 PIC X OCCURS 2.
       01 X3    PIC X(3) VALUE "ABC".
       01 A20   PIC X(20).
       PROCEDURE DIVISION.
           MOVE FUNCTION SUBSTITUTE(X3 "" "Q" SB2(ALL)) TO A20.
           STOP RUN.
*>--- test
*> id: pb247_substitute_flat_zero_length_arg3
*> rules: [AR-15.87.3-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB247 - ISO 15.87.3 r3's NEGATIVE SPACE on the table(ALL) (flat) bind path. r3 is
      *> "Neither argument-1 nor argument-2 shall be of zero length" - it names argument-1 and argument-2 and
      *> NOT argument-3, so a zero-length argument-3 (a deletion) is legal source and must keep compiling.
      *> The r3 walk over the pairs' argument-2 positions used to sit BELOW BindSubstitute's `if (flat)` early
      *> return, so on this path the rule was not enforced at all; moving it above the return risks the opposite
      *> error, and this fixture is what makes the over-rejection visible. 15.87.2 repeats the pair
      *> `[ANYCASE] [FIRST|LAST] argument-2 argument-3`, and 15.3 makes the ALL enumeration "as if each table
      *> element ... were specified", so the written call stands for
      *>     SUBSTITUTE("aXbXc" "X" "" "X" "Y")   - pair 1 = ("X" -> zero length), pair 2 = ("X" -> "Y")
      *> and 15.87.4 r3/r4's single left-to-right pass substitutes, at each position, the FIRST pair in listed
      *> order whose argument-2 matches: pair 1 wins at both occurrences of "X", replacing each with a
      *> zero-length string, so the returned value is "abc" - and pair 2 is never reached, which is exactly what
      *> shows the zero-length operand landed on the ARGUMENT-3 of pair 1 and not on an argument-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB247SUBFLAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SB2-T.
          05 SB2 PIC X OCCURS 2.
       01 A20   PIC X(10).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "X" TO SB2(1)
           MOVE "Y" TO SB2(2)
           MOVE FUNCTION SUBSTITUTE("aXbXc" "X" "" SB2(ALL)) TO A20
           DISPLAY "FLT=[" A20 "]"
           GOBACK.
END PROGRAM PB247SUBFLAT.
*>--- test
*> id: pb58-subst-zero
*> rules: [AR-15.87.3-3]
*> portable: unverified
*>---
      *> PB58 - the argument-screen predicate the class column could not carry. ISO 15.87.3 r3: "Neither argument-1 nor argument-2 shall be of zero length" - the first pair.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGSUBSTZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X3    PIC X(3) VALUE "ABC".
       01 X1    PIC X VALUE "A".
       01 N9    PIC 9(3) VALUE 5.
       01 N9V   PIC 9(3)V99 VALUE 5.5.
       01 S9    PIC S9(3) VALUE 5.
       01 C9    PIC 9(3) COMP VALUE 5.
       01 NAT   PIC N(2) VALUE N"AB".
       01 R     PIC S9(9)V99.
       01 T     PIC 9(4).
       01 A20   PIC X(20).
       01 TDEF  TYPEDEF STRONG.
          05 TF PIC X(2).
       01 SG    TYPE TDEF.
       PROCEDURE DIVISION.
           MOVE FUNCTION SUBSTITUTE(X3 "" "Z") TO A20.
           STOP RUN.
*>--- test
*> id: pb58-subst-zero2
*> rules: [AR-15.87.3-3]
*> portable: unverified
*>---
      *> PB58 - the argument-screen predicate the class column could not carry. ISO 15.87.3 r3: zero length in the second pair (every pair is checked).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGSUBSTZERO2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X3    PIC X(3) VALUE "ABC".
       01 X1    PIC X VALUE "A".
       01 N9    PIC 9(3) VALUE 5.
       01 N9V   PIC 9(3)V99 VALUE 5.5.
       01 S9    PIC S9(3) VALUE 5.
       01 C9    PIC 9(3) COMP VALUE 5.
       01 NAT   PIC N(2) VALUE N"AB".
       01 R     PIC S9(9)V99.
       01 T     PIC 9(4).
       01 A20   PIC X(20).
       01 TDEF  TYPEDEF STRONG.
          05 TF PIC X(2).
       01 SG    TYPE TDEF.
       PROCEDURE DIVISION.
           MOVE FUNCTION SUBSTITUTE(X3 "A" "Z" "" "Q") TO A20.
           STOP RUN.
