      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb415_initialize_multi_category_85
      *> rules: [FMT-14.9.20.2, GR-14.9.20.4-2, GR-14.9.20.4-5]
      *> portable: unverified
      *>---
      *> kb/Work PB415, re-verdicted by kb/Work PB5180: the edition-gate
      *> witness of ISO §2023:14.9.20.2's category-name SET. That set is
      *> the CHOICE INDICATORS of the format (§2023:5.2.6.4), and they
      *> are COBOL-2002's: §1985:VI.6.17.2 prints the five category words
      *> of a REPLACING item in plain braces, and §1985:IV.2.1.4 says
      *> "When braces, { } , enclose a portion of a general format, one
      *> of the options contained within the braces must be either
      *> explicitly specified or implicitly selected." So at 85 each
      *> REPLACING item names ONE category, and the two-category items
      *> on lines 32 and 34 are refused (COBOL0900, construct row
      *> initialize-replacing-category-set-2002). This file had pinned
      *> the opposite reading ("conforming COBOL-85 source"); the 1985
      *> text overturns it. The 2002+ behaviour is witnessed by
      *> pb415_initialize_category_set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB415MC85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 AB PIC A(3) VALUE "abc".
          05 AN PIC X(3) VALUE "xyz".
          05 NU PIC 9(3) VALUE 123.
          05 NE PIC ZZZ9 VALUE "  42".
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE G REPLACING ALPHABETIC ALPHANUMERIC DATA BY "Q".
           DISPLAY "T1=[" AB "][" AN "][" NU "][" NE "]".
           INITIALIZE G REPLACING NUMERIC NUMERIC-EDITED DATA BY 7.
           DISPLAY "T2=[" AB "][" AN "][" NU "][" NE "]".
           INITIALIZE G.
           DISPLAY "T3=[" AB "][" AN "][" NU "][" NE "]".
           STOP RUN.
      *>--- test
      *> id: pb6074_initialize_refmod_national_boolean
      *> rules: [GR-14.9.20.4-4, GR-14.9.20.4-5, GR-14.9.20.4-6, GR-8.4.3.3.4-6]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB6074 item 2 (PB5813 R1-3): the National and Boolean arms of the category a reference-modified
      *>   INITIALIZE receiver takes. §2023:8.4.3.3.4 GR6 (cite.py: OK): the unique data item "has the same class,
      *>   category, and usage as that defined for identifier-1" except that alphanumeric-edited, national-edited,
      *>   numeric and numeric-edited are rewritten, so a slice of a national item stays national and a slice of a
      *>   boolean item stays boolean. §2023:14.9.20.4 GR5 initializes an item of the category a REPLACING phrase names,
      *>   and GR6c (cite.py: OK) gives the default sender by category: national SPACES for national, ZEROES for boolean.
      *>   Legs (each display is its expected value):
      *>   M1 WN is N"ABCD"; its national slice (2:1) REPLACING NATIONAL by N"X" gives AXCD.
      *>   M2 the national slice (3:1) REPLACING ALPHANUMERIC changes nothing, as the slice is not alphanumeric: AXCD.
      *>   M3 the national slice (1:1) with no REPLACING phrase takes national space: " XCD".
      *>   M4 the boolean slice (2:2) of B"1111" with no REPLACING phrase takes zeroes: 1001.
      *>   M5 the boolean slice (3:1) of B"0000" REPLACING BOOLEAN by B"1" gives 0010.
      *>   M6 the same slice REPLACING NUMERIC by 1 changes nothing, the slice being boolean: 0000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6074I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WN PIC N(4) VALUE N"ABCD".
       01  WB PIC 1(4) VALUE B"1111".
       01  WC PIC 1(4) VALUE B"0000".
       01  WD PIC 1(4) VALUE B"0000".
       PROCEDURE DIVISION.
       P0.
           INITIALIZE WN (2:1) REPLACING NATIONAL DATA BY N"X".
           DISPLAY "M1[" WN "]".
           INITIALIZE WN (3:1) REPLACING ALPHANUMERIC DATA BY "Z".
           DISPLAY "M2[" WN "]".
           INITIALIZE WN (1:1).
           DISPLAY "M3[" WN "]".
           INITIALIZE WB (2:2).
           DISPLAY "M4[" WB "]".
           INITIALIZE WC (3:1) REPLACING BOOLEAN DATA BY B"1".
           DISPLAY "M5[" WC "]".
           INITIALIZE WD (3:1) REPLACING NUMERIC DATA BY 1.
           DISPLAY "M6[" WD "]".
           GOBACK.
       END PROGRAM PB6074I.
      *>--- test
      *> id: pb420_initialize_float_receiver_85
      *> rules: [GR-14.9.20.4-4, GR-14.9.20.4-6]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6842: NOT PORTABLE. COMP-1 and COMP-2 are no usages of the 1985 USAGE format (§1985:VI.5.14.2); a
      *> float item has no PICTURE, so no edited view of it exists.
      *>
      *> kb/Work PB420 — the IMPLICIT MOVE of ISO 14.9.20.4 GR4 into a FLOATING-POINT receiver, at the edition
      *> where the construct is oldest. USAGE COMP-1 / COMP-2 and the INITIALIZE REPLACING phrase are both
      *> COBOL-85, so every line below is conforming COBOL-85 source and the defect this file pins was
      *> reachable at EVERY edition: one float leaf anywhere in the group made the whole statement abort the
      *> run unit, while the identical explicit MOVE the same rule prescribes compiled and ran.
      *>
      *> THE RULE. 14.9.20.4 GR4: "Whether identifier-1 references an elementary item or a group item, the
      *> effect of the execution of the INITIALIZE statement is as though a series of implicit MOVE or SET
      *> statements, each of which has an elementary data item as its receiving operand, were executed." It
      *> then splits on the RECEIVER's category and on nothing else — "If the category of a receiving-operand
      *> is data-pointer, function-pointer, message-tag, object-reference, or program-pointer, the implicit
      *> statement is: SET receiving-operand TO sending-operand. Otherwise, the implicit statement is: MOVE
      *> sending-operand TO receiving-operand." A COMP-1/COMP-2 item is class numeric, category NUMERIC
      *> (8.5.2.4), so it takes the MOVE arm with no exemption of any kind: the same conversion, the same
      *> EC-DATA-OVERFLOW check (14.9.25.4 GR6 d)4.a) and the same store as `MOVE <the same sender> TO <it>`.
      *>
      *> EXPECTED, DERIVED FROM THE RULE BEFORE THE RUN:
      *>   T1  REPLACING NUMERIC DATA BY 7.5 — GR5c2 makes all three numeric leaves receiving-operands and
      *>       GR6b makes literal-1 the sender. The implicit MOVE into F1 (COMP-1) and F2 (COMP-2) stores the
      *>       algebraic value: 7.5 is exactly representable in both IEEE binary32 and binary64, so both read
      *>       back 7.5. The implicit MOVE into N (PIC 9(3)) aligns by decimal point and truncates the
      *>       fraction the receiver has no positions for (14.6.8.2) -> 7.
      *>   T2  REPLACING NUMERIC DATA BY S, an identifier-2 sender (COMP-2 holding 4.25, again exact in both
      *>       precisions). Same GR6b arm, the other operand form -> 4.25 / 4.25 / 4.
      *>   T3  the bare form: no VALUE and no REPLACING phrase, so GR5c4 makes every possible receiving-operand
      *>       one, and GR6c's table gives a NUMERIC receiver "Figurative constant ZEROES" -> 0 / 0 / 0.
      *>   T4  a TABLE of COMP-2. GR5b2: "If the elementary data item is a table element, each occurrence of
      *>       the elementary data item is a possible receiving-operand" -> every occurrence takes 3.5.
      *>   T5  the BYTE IDENTITY the one-seam repair must preserve. W holds the twelve window characters an
      *>       explicit `MOVE 3.5` into both leaves deposits; the INITIALIZE then re-deposits into the same
      *>       REDEFINES window. 13.18.44.4 GR1 gives R and R2 one storage area, so the implicit MOVE must
      *>       leave exactly the bytes the explicit one did -> MATCH.
      *>   T6  ACCEPT's Format-2 transfer, whose 14.9.1.4 GR6 is the same rule read from the other end: "The
      *>       ACCEPT statement causes the information requested to be transferred to the data item specified
      *>       by identifier-2 according to the rules for the MOVE statement." GR12 makes DAY-OF-WEEK a
      *>       conceptual unsigned integer, 1 = Monday through 7 = Sunday, so a float receiver holds a value
      *>       in that closed range on every day the test can run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB420FL85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE COMP-2.
       01 G.
          05 F1 USAGE COMP-1.
          05 F2 USAGE COMP-2.
          05 N PIC 9(3).
       01 T.
          05 TE OCCURS 3 TIMES USAGE COMP-2.
       01 R.
          05 RF1 USAGE COMP-2.
          05 RF2 USAGE COMP-1.
       01 R2 REDEFINES R PIC X(12).
       01 W PIC X(12).
       01 DW USAGE COMP-2.
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE G REPLACING NUMERIC DATA BY 7.5.
           MOVE N TO N-E
           DISPLAY "T1=[" F1 "][" F2 "][" N-E "]".
           MOVE 4.25 TO S.
           INITIALIZE G REPLACING NUMERIC DATA BY S.
           MOVE N TO N-E
           DISPLAY "T2=[" F1 "][" F2 "][" N-E "]".
           INITIALIZE G.
           MOVE N TO N-E
           DISPLAY "T3=[" F1 "][" F2 "][" N-E "]".
           INITIALIZE T REPLACING NUMERIC DATA BY 3.5.
           DISPLAY "T4=[" TE (1) "][" TE (2) "][" TE (3) "]".
           MOVE 3.5 TO RF1.
           MOVE 3.5 TO RF2.
           MOVE R2 TO W.
           MOVE 0 TO RF1.
           MOVE 0 TO RF2.
           INITIALIZE R REPLACING NUMERIC DATA BY 3.5.
           IF R2 = W
               DISPLAY "T5=[MATCH]"
           ELSE
               DISPLAY "T5=[DIFFER]"
           END-IF.
           ACCEPT DW FROM DAY-OF-WEEK.
           IF DW >= 1 AND DW <= 7
               DISPLAY "T6=[IN-RANGE]"
           ELSE
               DISPLAY "T6=[OUT-OF-RANGE]"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM PB420FL85.
      *>--- test
      *> id: pb4512-initialize-to-value-below-2002
      *> rules: [GR-14.9.20.4-6]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4512NG.
      *> kb/Work PB4512 -- the VALUE phrase of INITIALIZE (ISO 14.9.20.4 GR6 a) 3.) is a COBOL-2002 addition: the
      *> COBOL-85 INITIALIZE has only the REPLACING phrase, so INITIALIZE ... ALL TO VALUE over an edited item is
      *> refused at 85 (COBOL0831).
      *>   cite.py: OK  §2023:14.9.20.4 GR6a.3  (General rules)
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC XXBXX VALUE "AB CD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INITIALIZE E1 ALL TO VALUE
           STOP RUN.
      *>--- test
      *> id: pb393_initialize_odo_group
      *> rules: [GR-14.9.20.4-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB393 (accepted from 2002: §1985:VI.6.17.3 SR4 forbids this INITIALIZE at 85, kb/Work PB5088).
      *> ISO 1989:2023 14.9.20.4 GR8: "If identifier-1 references a group data item, affected
      *> elementary data items are initialized in the sequence of their definition within the group data item.
      *> For a variable-occurrence data item, the number of occurrences initialized is determined by the rules
      *> of the OCCURS clause for a receiving data item." identifier-1 IS a receiving operand (14.9.20.3 SR7),
      *> so 13.18.38.4 GR8 decides, and it decides DIFFERENTLY per quadrant:
      *>   GR8a - data-name-1 OUTSIDE the group: "only that part of the table area that is specified by the
      *>          value of the data item referenced by data-name-1 at the start of the operation will be used".
      *>          G-OUT depends on CNT = 3, so occurrences 1..3 are initialized (to the 14.9.20.4 GR6c
      *>          alphanumeric default, SPACES); 4 and 5 are outside the operation and 13.18.38.4 GR7 makes
      *>          their content undefined, so this fixture does not read them.
      *>   GR8b - data-name-1 INSIDE the group and the group receiving: "the maximum length of the group will
      *>          be used". G-IN depends on GI-N, which is subordinate to it, so ALL FIVE occurrences are
      *>          initialized even though GI-N held 2 - which is what B= proves by reading 4 and 5. GI-N itself
      *>          is an affected elementary item of category numeric and takes GR6c's ZEROES, shown by N=.
      *> Before this fixture an occurs-depending group resolved to an OdoGroupPlace - a decorator over the
      *> member place - which INITIALIZE's storage-form switch met in its `_ => null` arm: this whole program
      *> compiled clean and ABORTED the run unit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB393INIODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 3.
       01 G-OUT.
          05 GO-T PIC X(2) OCCURS 1 TO 5 TIMES DEPENDING ON CNT.
       01 G-IN.
          05 GI-N PIC 9(3) VALUE 2.
          05 GI-T PIC X(2) OCCURS 1 TO 5 TIMES DEPENDING ON GI-N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ZZ" TO GO-T (1).
           MOVE "ZZ" TO GO-T (2).
           MOVE "ZZ" TO GO-T (3).
           MOVE 5 TO GI-N.
           MOVE "YY" TO GI-T (1).
           MOVE "YY" TO GI-T (2).
           MOVE "YY" TO GI-T (3).
           MOVE "YY" TO GI-T (4).
           MOVE "YY" TO GI-T (5).
           MOVE 2 TO GI-N.
           INITIALIZE G-OUT.
           DISPLAY "A=[" GO-T (1) "][" GO-T (2) "][" GO-T (3) "]".
           INITIALIZE G-IN.
           DISPLAY "N=[" GI-N "]".
           MOVE 5 TO GI-N.
           DISPLAY "B=[" GI-T (1) "][" GI-T (4) "][" GI-T (5) "]".
           GOBACK.
       END PROGRAM PB393INIODO.
      *>--- test
      *> id: pb416_initialize_operand_screens_85
      *> rules: [SR-14.9.20.3-1, SR-14.9.20.3-4, SR-14.9.20.3-5, SR-14.9.20.3-7, 1985-SR-VI.6.17.3-2, 1985-SR-VI.6.17.3-5, 1985-SR-VI.6.17.3-6]
      *> accept: [85]
      *>---
      *> kb/Work PB416 — the POSITIVE side of the four §2023:14.9.20.3 screens INITIALIZE never asked, at COBOL-85,
      *> where every one of the four rules already applies (INITIALIZE, its REPLACING phrase and the five classic
      *> category names are all COBOL-85; the negatives are tests/conformance/negative/pb416-*).
      *>
      *> A screen is only as good as what it still ADMITS, so this file is the over-rejection witness for all
      *> four: SR1 (identifier-1's class), SR4 (the implied MOVE's validity), SR5 (no RENAMES on identifier-1)
      *> and SR7 (identifier-1 is the receiving operand, and therefore subject to the receiving-operand
      *> prohibitions). The negative witnesses are five files under tests/conformance/negative/.
      *>
      *> EXPECTED, DERIVED FROM THE STANDARD BEFORE THE RUN:
      *>   T1  INITIALIZE G REPLACING <five '85 categories>. §2023:14.9.20.3 SR4's second paragraph admits every one
      *>       of these pairs, because §2023:14.9.25.3 Table 16 marks each "Yes":
      *>         ALPHABETIC          BY "Q"    — Alphanumeric row x Alphabetic column      -> AB = "Q  "
      *>         ALPHANUMERIC        BY "pqr"  — Alphanumeric row x Alphanumeric column    -> AN = "pqr"
      *>         ALPHANUMERIC-EDITED BY "mn"   — Alphanumeric row x Alphanumeric column    -> AE = "mn   "
      *>                                         (PIC XXBXX: data positions 1,2,4,5 take "mn" then space fill,
      *>                                          the B inserts a space at position 3 — §2023:13.18.40.5 GR3)
      *>         NUMERIC             BY 42     — Numeric/Integer row x Numeric column      -> NU =  42
      *>         NUMERIC-EDITED      BY 9      — Numeric/Integer row x Numeric column      -> NE = "   9"
      *>       IX is USAGE INDEX and is SUBORDINATE to identifier-1, so §2023:14.9.20.4 GR5a.1 excludes it from the
      *>       receiver set SILENTLY — that exclusion is NOT SR1 and must keep its silence; SR1 is a rule about
      *>       identifier-1 itself.
      *>   T2  the bare COBOL-85 form (GR5c4 + GR6c's fill table): SPACES for the three character categories
      *>       (alphabetic, alphanumeric, alphanumeric-edited) and ZEROES for numeric; the numeric-edited
      *>       receiver takes the figurative ZERO through the ordinary MOVE editing path, PIC ZZZ9 suppressing
      *>       the leading zeros -> "   0".
      *>   T3  identifier-1 of CLASS NUMERIC — one of the eight classes SR1 admits (§2023:8.5.2.1 Table 2). -> "   0"
      *>   T4  identifier-1 of CLASS ALPHABETIC — likewise admitted; GR6c fills it with SPACES. -> "    "
      *>   T5  identifier-1 that is a level-01 group with a level-66 RENAMES entry BESIDE it. SR5 forbids a
      *>       RENAMES clause in the data description entry of identifier-1, and REC's entry has none — the
      *>       66 entry is a separate entry, not storage subordinate to REC (§2023:13.18.45), so REC is initialized
      *>       whole and the rule does not reach it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB416OS85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 AB PIC A(3) VALUE "abc".
          05 AN PIC X(3) VALUE "xyz".
          05 AE PIC XXBXX VALUE "ab cd".
          05 IX USAGE INDEX.
          05 NU PIC 9(3) VALUE 123.
          05 NE PIC ZZZ9 VALUE "  42".
       01 SOLO-NUM PIC 9(4) VALUE 77.
       01 SOLO-ALPHA PIC A(4) VALUE "wxyz".
       01 REC.
          05 R1 PIC 9(3) VALUE 555.
          05 R2 PIC X(3) VALUE "def".
       66 R-BOTH RENAMES R1 THRU R2.
       01  NU-E PIC ZZ9.
       01  SOLO-NUM-E PIC ZZZ9.
       01  R1-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE G REPLACING ALPHABETIC DATA BY "Q"
                                  ALPHANUMERIC DATA BY "pqr"
                                  ALPHANUMERIC-EDITED DATA BY "mn"
                                  NUMERIC DATA BY 42
                                  NUMERIC-EDITED DATA BY 9.
           MOVE NU TO NU-E
           DISPLAY "T1=[" AB "][" AN "][" AE "][" NU-E "][" NE "]".
           INITIALIZE G.
           MOVE NU TO NU-E
           DISPLAY "T2=[" AB "][" AN "][" AE "][" NU-E "][" NE "]".
           INITIALIZE SOLO-NUM.
           MOVE SOLO-NUM TO SOLO-NUM-E
           DISPLAY "T3=[" SOLO-NUM-E "]".
           INITIALIZE SOLO-ALPHA.
           DISPLAY "T4=[" SOLO-ALPHA "]".
           INITIALIZE REC.
           MOVE R1 TO R1-E
           DISPLAY "T5=[" R1-E "][" R2 "]".
           EXIT PROGRAM.
       END PROGRAM PB416OS85.
      *>--- test
      *> id: pb1154-initialize-multi-in-f3
      *> rules: [SR-14.9.20.3-2]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.20.3 SR2 — "Identifier-1 shall be specified only once if the
      *> INITIALIZE statement is specified in imperative-statement-1 of an
      *> exception-checking PERFORM statement." The rule counts the metavariable
      *> identifier-1, which the general format repeats, so INITIALIZE N M names it
      *> twice (kb/Work PB417).
      *>   cite.py: OK  §2023:14.9.20.3 SR2  (Syntax rules)
      *> The statement is the only violation; the program is otherwise legal.
      *> Expected: COBOL1614, positioned at the offending statement (kb/Work PB1154).
      *> ONLY 2023 is named: the exception-checking PERFORM is new in
      *> COBOL-2023 (Annex E.3.3 item 36).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1154I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               INITIALIZE N M
           WHEN EC-SIZE
               DISPLAY "A"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: l1-initialize-replacing-category-repeat
      *> rules: [SR-14.9.20.3-6]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.20.3 SR6 INITIALIZE statement — "The same category shall not be repeated in a
      *> REPLACING phrase."
      *>   python scripts/spec/cite.py --check 14.9.20.3 "The same category shall not be repeated
      *>   in a REPLACING phrase."  ->  OK  §2023:14.9.20.3 SR6  (Syntax rules)
      *>
      *> WHY IT REJECTS AT EVERY EDITION. SR6 is a SYNTAX rule, so source that violates it is not a
      *> conforming source program and the compiler owes a diagnostic rather than a behaviour. The
      *> rule text is unchanged across the four editions this compiler targets, and the REPLACING
      *> phrase together with the five category words spellable here is a COBOL-85 construct, so
      *> nothing about this fixture is edition-gated: the reject-at header names all four.
      *>
      *> ⛔ SR6 IS ABOUT THE CATEGORY, NOT ABOUT ADJACENCY, and that is why the repeat here is
      *> SEPARATED. A screen that compared each REPLACING phrase only with its immediate predecessor
      *> would accept this program; a screen that decides on the category the phrase names rejects
      *> it. The two NUMERIC phrases are the violation; the ALPHANUMERIC phrase between them is a
      *> legal, distinct category and must not itself be diagnosed.
      *>
      *> ⛔ EVERYTHING ELSE HERE IS LEGAL, so SR6 is the ONLY ground on which this program can be
      *> rejected — a fixture that also broke a second rule would keep passing for the wrong reason
      *> if the SR6 screen ever stopped firing:
      *>   SR1  identifier-1 (G) is an alphanumeric group item (no GROUP-USAGE clause, not strongly
      *>        typed: §2023:13.18.29.4 GR3), so of class alphanumeric (§2023:8.5.2.1) — admitted outright
      *>        ("Identifier-1 shall be strongly typed or of class alphabetic, alphanumeric,
      *>        boolean, message-tag, national, numeric, object, or pointer.").
      *>   SR3  no DATA-POINTER / FUNCTION-POINTER / MESSAGE-TAG / OBJECT-REFERENCE /
      *>        PROGRAM-POINTER category is named, so identifier-2 is not required and a literal-1
      *>        sender is admissible.
      *>   SR4  "a MOVE statement with identifier-2 or literal-1 as the sending item and an item of
      *>        the specified category as the receiving operand shall be valid" — MOVE 7 TO a
      *>        numeric item and MOVE "ABC" TO an alphanumeric item are both Table-16 'Yes' cells
      *>        (numeric integer -> numeric; alphanumeric -> alphanumeric).
      *>   SR5  no data description entry here carries a RENAMES clause.
      *>
      *> The category words are the standard's own spellings from the §2023:14.9.20.2 category-name
      *> figure ("Every one of the thirteen words is underlined (required word)"), so this fixture
      *> does not depend on any spelling the general format does not define.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1INIREP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 G-N1 PIC 9(3).
           05 G-A1 PIC X(3).
           05 G-N2 PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE G
               REPLACING NUMERIC DATA BY 7
                         ALPHANUMERIC DATA BY "ABC"
                         NUMERIC DATA BY 9.
           DISPLAY G-N1 G-A1 G-N2.
           STOP RUN.
      *>--- test
      *> id: pb6488-s2-init-category-2002
      *> rules: [SR-14.9.20.3-6]
      *> portable: unverified
      *>---
      *> PB6488 S2: the 2002 counterpart of l1-initialize-replacing-category-repeat, the same program. At --std 2002 the message cites this
      *> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> ISO §2023:14.9.20.3 SR6 INITIALIZE statement — "The same category shall not be repeated in a
      *> REPLACING phrase."
      *>   python scripts/spec/cite.py --check 14.9.20.3 "The same category shall not be repeated
      *>   in a REPLACING phrase."  ->  OK  §2023:14.9.20.3 SR6  (Syntax rules)
      *>
      *> WHY IT REJECTS AT EVERY EDITION. SR6 is a SYNTAX rule, so source that violates it is not a
      *> conforming source program and the compiler owes a diagnostic rather than a behaviour. The
      *> rule text is unchanged across the four editions this compiler targets, and the REPLACING
      *> phrase together with the five category words spellable here is a COBOL-85 construct, so
      *> nothing about this fixture is edition-gated: the reject-at header names all four.
      *>
      *> ⛔ SR6 IS ABOUT THE CATEGORY, NOT ABOUT ADJACENCY, and that is why the repeat here is
      *> SEPARATED. A screen that compared each REPLACING phrase only with its immediate predecessor
      *> would accept this program; a screen that decides on the category the phrase names rejects
      *> it. The two NUMERIC phrases are the violation; the ALPHANUMERIC phrase between them is a
      *> legal, distinct category and must not itself be diagnosed.
      *>
      *> ⛔ EVERYTHING ELSE HERE IS LEGAL, so SR6 is the ONLY ground on which this program can be
      *> rejected — a fixture that also broke a second rule would keep passing for the wrong reason
      *> if the SR6 screen ever stopped firing:
      *>   SR1  identifier-1 (G) is an alphanumeric group item (no GROUP-USAGE clause, not strongly
      *>        typed: §2023:13.18.29.4 GR3), so of class alphanumeric (§2023:8.5.2.1) — admitted outright
      *>        ("Identifier-1 shall be strongly typed or of class alphabetic, alphanumeric,
      *>        boolean, message-tag, national, numeric, object, or pointer.").
      *>   SR3  no DATA-POINTER / FUNCTION-POINTER / MESSAGE-TAG / OBJECT-REFERENCE /
      *>        PROGRAM-POINTER category is named, so identifier-2 is not required and a literal-1
      *>        sender is admissible.
      *>   SR4  "a MOVE statement with identifier-2 or literal-1 as the sending item and an item of
      *>        the specified category as the receiving operand shall be valid" — MOVE 7 TO a
      *>        numeric item and MOVE "ABC" TO an alphanumeric item are both Table-16 'Yes' cells
      *>        (numeric integer -> numeric; alphanumeric -> alphanumeric).
      *>   SR5  no data description entry here carries a RENAMES clause.
      *>
      *> The category words are the standard's own spellings from the §2023:14.9.20.2 category-name
      *> figure ("Every one of the thirteen words is underlined (required word)"), so this fixture
      *> does not depend on any spelling the general format does not define.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2INITCATEGORY2002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 G-N1 PIC 9(3).
           05 G-A1 PIC X(3).
           05 G-N2 PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE G
               REPLACING NUMERIC DATA BY 7
                         ALPHANUMERIC DATA BY "ABC"
                         NUMERIC DATA BY 9.
           DISPLAY G-N1 G-A1 G-N2.
           STOP RUN.
      *>--- test
      *> id: pb415-initialize-category-repeated-word
      *> rules: [SR-14.9.20.3-6, FMT-14.9.20.2]
      *> portable: unverified
      *>---
      *> kb/Work PB415 — ISO 5.2.6.4 (choice indicators): "one or more of the alternatives contained within the
      *> choice indicators shall be specified, but any single alternative shall be specified only once", and
      *> 14.9.20.3 SR6: "The same category shall not be repeated in a REPLACING phrase." The two rules are the
      *> same ban at two scopes — within ONE category-name, and across the phrase's items — and this program
      *> breaks the first, which only became expressible when category-name became a SET.
      *> The compiler evaluates both against ONE accumulator, so `NUMERIC NUMERIC` here and `NUMERIC … NUMERIC`
      *> in two separate REPLACING items are diagnosed identically (COBOL0834).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB415NREP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 N1 PIC 9(3) VALUE 123.
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE G REPLACING NUMERIC NUMERIC DATA BY 7.
           STOP RUN.
