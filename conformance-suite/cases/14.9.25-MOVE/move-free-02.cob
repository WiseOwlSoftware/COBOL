*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb370_move_first_condition
*> rules: [GR-14.9.25.4-1, GR-14.9.49.4-11]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.49.4 GR11: "The exception condition that is used to
      *> determine which USE statement to select is the first one that
      *> occurs in the order of evaluation of the statement that causes
      *> the exception to exist." For a MOVE the order is §2023:14.9.25.4
      *> GR1's: identifier-1's "reference modifier, subscript, or
      *> function-identifier is evaluated only once, immediately before
      *> data is moved to the first of the receiving operands", and
      *> "Item identification for identifier-2 is performed immediately
      *> before the data is moved to the respective data item" - the
      *> sender is evaluated FIRST, as §2023:14.6.4's left-to-right order
      *> also has it (kb/Work PB370). Every leg below makes BOTH
      *> operands raise a fatal condition, and the two conditions
      *> differ, so the declarative that runs names the operand that was
      *> evaluated first. Each leg is written in both orders.
      *>   A  MOVE X (1:L) TO T (I): the sender's reference modifier
      *>      (EC-BOUND-REF-MOD) before the receiver's subscript.
      *>   B  MOVE T (I) TO X (1:L): the sender's subscript
      *>      (EC-BOUND-SUBSCRIPT) before the receiver's slice.
      *>   C  MOVE N (I) TO O (1): the sender's subscript before the
      *>      receiver's occurs-depending reference, which §2023:13.18.38.4
      *>      GR7 checks (EC-BOUND-ODO: D lies outside 1 TO 3).
      *>   D  MOVE O (1) TO N (I): the mirror - EC-BOUND-ODO.
      *>   E  MOVE X (1:L) TO T (I) (1:2): a receiving slice of a
      *>      subscripted element - the sender's EC-BOUND-REF-MOD.
      *>   F  MOVE X (1:L) TO T (FUNCTION SQRT (NEG)): the receiver's
      *>      subscript holds a function whose argument is outside its
      *>      domain (EC-ARGUMENT-FUNCTION); the sender's
      *>      EC-BOUND-REF-MOD is first.
      *>   G  MOVE FUNCTION SQRT (NEG) TO N (I): the mirror - the
      *>      sending function-identifier's EC-ARGUMENT-FUNCTION.
      *>   I  MOVE X (1:L) TO BX: BX is BASED with its address NULL, so
      *>      identifying it raises EC-DATA-PTR-NULL (§2023:13.18.5.4 GR3);
      *>      the sender's EC-BOUND-REF-MOD is first.
      *>   J  MOVE BX TO X (1:L): the mirror - EC-DATA-PTR-NULL.
      *>   H  EVALUATE V WHEN "Z" THRU "A" ... WHEN T (I): the first
      *>      condition is NONFATAL - §2023:14.7.8 GR2 sets EC-RANGE-INVALID
      *>      for a range whose start is greater than its end, and
      *>      "upon completion of any exception processing, execution
      *>      proceeds as if the range of values were empty" - so its
      *>      declarative runs first (§2023:14.6.13.1.4 GR3), and the second
      *>      WHEN's EC-BOUND-SUBSCRIPT runs the other one after it.
      *> Each fatal declarative resumes at the next statement, so a
      *> leg's second fatal condition is never reached. The control leg moves the
      *> same operand shapes in range and shows the values arrive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB370MF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 T PIC X(4) OCCURS 3 TIMES.
       01 NT.
          05 N PIC 9(4) OCCURS 3 TIMES.
       01 D  PIC 99 VALUE 9.
       01 OT.
          05 O PIC 9(4) OCCURS 1 TO 3 TIMES DEPENDING ON D.
       01 X  PIC X(8) VALUE "ABCDEFGH".
       01 I  PIC 99 VALUE 9.
       01 L  PIC 99 VALUE 50.
       01 NEG PIC S99 VALUE -4.
       01 V  PIC X VALUE "M".
       01 BX PIC X(4) BASED.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SUB SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D-SUB-P.
           DISPLAY "  SELECTED EC-BOUND-SUBSCRIPT"
           RESUME AT NEXT STATEMENT.
       D-REF SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       D-REF-P.
           DISPLAY "  SELECTED EC-BOUND-REF-MOD"
           RESUME AT NEXT STATEMENT.
       D-ODO SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-ODO.
       D-ODO-P.
           DISPLAY "  SELECTED EC-BOUND-ODO"
           RESUME AT NEXT STATEMENT.
       D-ARG SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       D-ARG-P.
           DISPLAY "  SELECTED EC-ARGUMENT-FUNCTION"
           RESUME AT NEXT STATEMENT.
       D-PTR SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-PTR-NULL.
       D-PTR-P.
           DISPLAY "  SELECTED EC-DATA-PTR-NULL"
           RESUME AT NEXT STATEMENT.
       D-RNG SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INVALID.
       D-RNG-P.
           DISPLAY "  SELECTED EC-RANGE-INVALID".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           >>TURN EC-BOUND EC-ARGUMENT EC-RANGE EC-DATA CHECKING ON
           DISPLAY "A MOVE X (1:L) TO T (I)"
           MOVE X (1:L) TO T (I)
           DISPLAY "B MOVE T (I) TO X (1:L)"
           MOVE T (I) TO X (1:L)
           DISPLAY "C MOVE N (I) TO O (1)"
           MOVE N (I) TO O (1)
           DISPLAY "D MOVE O (1) TO N (I)"
           MOVE O (1) TO N (I)
           DISPLAY "E MOVE X (1:L) TO T (I) (1:2)"
           MOVE X (1:L) TO T (I) (1:2)
           DISPLAY "F MOVE X (1:L) TO T (FUNCTION SQRT (NEG))"
           MOVE X (1:L) TO T (FUNCTION SQRT (NEG))
           DISPLAY "G MOVE FUNCTION SQRT (NEG) TO N (I)"
           MOVE FUNCTION SQRT (NEG) TO N (I)
           DISPLAY "I MOVE X (1:L) TO BX"
           MOVE X (1:L) TO BX
           DISPLAY "J MOVE BX TO X (1:L)"
           MOVE BX TO X (1:L)
           DISPLAY "H EVALUATE V WHEN Z THRU A WHEN T (I)"
           EVALUATE V
               WHEN "Z" THRU "A" DISPLAY "  WHEN-1"
               WHEN T (I) DISPLAY "  WHEN-2"
               WHEN OTHER DISPLAY "  WHEN-OTHER"
           END-EVALUATE
           MOVE 2 TO I
           MOVE 4 TO L
           MOVE 3 TO D
           MOVE 9 TO NEG
           MOVE X (1:L) TO T (I)
           MOVE FUNCTION SQRT (NEG) TO N (I)
           MOVE N (I) TO O (1)
           DISPLAY "CONTROL T (2) = " T (2) " N (2) = " N (2)
               " O (1) = " O (1)
           GOBACK.
END PROGRAM PB370MF.
*>--- test
*> id: l1_move_overlap_same_entry
*> rules: [GR-14.9.25.4-10]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.25.4 GR10 MOVE statement — "Additional rules and explanations relative to this
      *> statement are given in 14.6.10, Overlapping operands."
      *>   python scripts/spec/cite.py --check 14.9.25.4 "Additional rules and explanations relative
      *>   to this statement are given in 14.6.10, Overlapping operands."  ->  OK  §2023:14.9.25.4 GR10
      *>
      *> GR10 IS A CROSS-REFERENCE, SO WHAT IT OBLIGES IS §2023:14.6.10 — held through a MOVE. §2023:14.6.10
      *> has two normative rules and only ONE of them can be pinned:
      *>   rule 1  "When the data items are not described by the same data description entry, the
      *>           result of the statement is undefined." — an UNCONSTRAINED case; every behaviour
      *>           conforms and no golden can exist for it (a REDEFINES window over the sender is
      *>           exactly this case, and its result would pin an implementation choice).
      *>   rule 2  "When the data items are described by the same data description entry, the result
      *>           of the statement is the same as if the data items shared no part of their
      *>           respective storage areas." — a DEFINITE result, and the whole content of this
      *>           golden.
      *>   python scripts/spec/cite.py --check 14.6.10 "When the data items are described by the
      *>   same data description entry, the result of the statement is the same as if the data items
      *>   shared no part of their respective storage areas."  ->  OK  §2023:14.6.10 GR2
      *>
      *> ⛔ WHICH MOVES §2023:14.6.10 ACTUALLY REACHES. Its opening sentence applies only where "the rules
      *> for the statement do not provide for a specific result"
      *>   python scripts/spec/cite.py --check 14.6.10 "the rules for the statement do not provide
      *>   for a specific result"  ->  OK  §2023:14.6.10  (Overlapping operands)
      *> and §2023:14.9.25.4 GR6b already provides one for two same-item shapes: an alphanumeric-edited
      *> or national-edited operand is UNDEFINED (GR6 b) 1., cite.py --check 14.9.25.4 -> OK) and a
      *> variable-length operand goes through a temporary (GR6 b) 2.). Every case below is therefore
      *> chosen to fall OUTSIDE both, so that §2023:14.6.10 GR2 is what governs it. NUMERIC-EDITED is
      *> deliberately included precisely because GR6 b) 1. names only the two EDITED ALPHANUMERIC /
      *> NATIONAL categories and not it.
      *> GR6 c) is NOT the specific result §2023:14.6.10 defers to: §2023:14.6.10's opening asks whether the
      *> rules for the statement provide a result IN THE OVERLAP CIRCUMSTANCE, and GR6 b) is the only
      *> MOVE rule written about a sending and a receiving operand that reference the same data item.
      *> GR6 c) would in any case give the same four values, so nothing here turns on which reading
      *> is preferred.
      *>   python scripts/spec/cite.py --check 14.9.25.4 "When the receiving data item is described
      *>   with the same usage specification as the sending operand, the data in the sending operand
      *>   is transferred to the receiving data item without change."  ->  OK  §2023:14.9.25.4 GR6 2.
      *>
      *> EXPECTED OUTPUT, derived from rule 2 — "as if the data items shared no part of their
      *> storage areas" means the result equals a move of the sender's ORIGINAL content into a
      *> distinct item of the same description, i.e. the content is preserved exactly:
      *>   ELEM   fixed-length alphanumeric, sender and receiver the same entry. Not GR6 b) 1. (not
      *>          edited), not GR6 b) 2. (not variable-length), so rule 2 governs: [ABCDE].
      *>   GRP    a group receiver is not an elementary move, so GR4 treats it "exactly as if it
      *>          were an alphanumeric to alphanumeric elementary move, except that there is no
      *>          conversion of data from one form of internal representation to another"
      *>          (cite.py --check 14.9.25.4 -> OK, rule 4). Equal length, rule 2: [PQ|456].
      *>   NUM    the numeric store path. Rule 2 preserves the value, read out through PIC -999.99
      *>          (§2023:13.18.40.5 GR5, Table 8: '-' renders as the minus character for a negative
      *>          value) with the fraction aligned by decimal point: [-012.34].
      *>   EDIT   numeric-edited to itself. GR5 — "De-editing takes place only when the sending
      *>          operand is a numeric-edited data item and the receiving item is a numeric or a
      *>          numeric-edited data item" (cite.py --check 14.9.25.4 -> OK, rule 5) — so the move
      *>          de-edits to -123 and re-edits; rule 2 requires the same answer a non-overlapping
      *>          pair would give, which by Table 8 is [-123].
      *> §2023:14.6.10 GR2's only reachable circumstance is the SELF-MOVE: two data items described by
      *> the same data description entry can share storage only by being the same occurrence, since
      *> the clause's closing paragraph excludes reference modification ("the unique data item
      *> produced by reference modification is not considered to be the same data description entry
      *> as any other data description entry", cite.py --check 14.6.10 -> OK, rule 2) and distinct
      *> OCCURS elements do not overlap. What this golden pins is that all four store paths — fixed-
      *> length alphanumeric, group, numeric and numeric-edited — leave a self-move's content EXACTLY
      *> as a non-overlapping pair would, and that none of them is diverted into GR6 b)'s undefined
      *> arm. (Note that these four are full self-identities, so the golden does NOT discriminate
      *> against a byte-by-byte in-place copy, which is the identity on each of them.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1MVOVL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X    PIC X(5)     VALUE "ABCDE".
       01 W-N    PIC S9(3)V99 VALUE -12.34.
       01 W-NE   PIC -999.
       01 W-E    PIC -999.99.
       01 W-G.
           05 W-GP PIC X(2) VALUE "PQ".
           05 W-GQ PIC 9(3) VALUE 456.
       PROCEDURE DIVISION.
       MAIN.
           MOVE W-X TO W-X
           DISPLAY "ELEM=[" W-X "]"
           MOVE W-G TO W-G
           DISPLAY "GRP=[" W-GP "|" W-GQ "]"
           MOVE W-N TO W-N
           MOVE W-N TO W-E
           DISPLAY "NUM=[" W-E "]"
           MOVE -123 TO W-NE
           MOVE W-NE TO W-NE
           DISPLAY "EDIT=[" W-NE "]"
           GOBACK.
END PROGRAM L1MVOVL.
*>--- test
*> id: pb425_zero_length_item_move
*> rules: [GR-14.9.25.4-2]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 §2023:14.9.25.4 GR2's EXCLUSION and GR1's ZERO-LENGTH-ITEM clause (kb/Work PB425).
      *> This is the 2014 half of the rule only because its two probes need a DYNAMIC LENGTH item (§2023:13.18.19,
      *> a COBOL-2014 addition); the RULE does not differ by edition.
      *>
      *> (1) THE EXCLUSION, and that it is PER RECEIVING OPERAND.  GR2 substitutes SPACE only when "the
      *>     receiving operand is other than a dynamic-length elementary item", so a dynamic-length receiver
      *>     keeps the zero-length value and its current length is 0 (§2023:8.5.1.10.4: "If the length of the
      *>     sending operand is zero, no data is moved and the new length ... is set to zero").  One MOVE with
      *>     BOTH kinds of receiver proves the qualifier is read per receiver: LEN=0 for the dynamic-length
      *>     item AND the substituted SPACE fill for the numeric one, from one statement.
      *> (2) GR1: "If identifier-1 is a zero-length item, it is as if literal-1 were specified as a zero-length
      *>     literal" — which lands back in GR2.  A DYNAMIC LENGTH sending item at current length zero
      *>     (§2023:8.5.4 GR4) therefore stores the SPACE fill into a numeric receiver, and the SAME item at a
      *>     non-zero length converts normally; both are shown so the runtime test is measured as a test.
      *> (3) The same route through a FUNCTION-IDENTIFIER sender (§2023:8.5.4 GR6, "an intrinsic function that
      *>     returns a zero-length value").  FUNCTION TRIM of an all-space argument is zero-length by
      *>     §2023:15.96.4 RV4 ("If argument-1 contains only characters that are argument-2, spaces if argument-2 is
      *>     not specified, ... the returned value is of length zero"), and GR1's other sentence, "the ...
      *>     function-identifier is evaluated only once", is what lets the length be read without a second call.
      *> Expected values are computed from the rule: the SPACE fill into PIC 9(3) is three spaces — the same
      *> content MOVE SPACE TO that item deposits — and into PIC ZZ9 it is the whole-width fill, not an edit
      *> of zero.  "  77" / " 77" are the ordinary conversions, shown to prove nothing else moved.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB425-ZERO-LEN-ITEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D-DYN   PIC X DYNAMIC LENGTH LIMIT IS 10.
       01 R-NUM   PIC 9(3) VALUE 123.
       01 R-NED   PIC ZZ9.
       01 W-LEN   PIC 9(2).
       01 W-BLANK PIC X(4) VALUE "    ".
       01 W-FULL  PIC X(4) VALUE "  12".
       PROCEDURE DIVISION.
       MAIN.
      *> ── (1) the exclusion, per receiving operand ──
           MOVE "PRESET" TO D-DYN.
           MOVE "" TO D-DYN, R-NUM.
           MOVE FUNCTION LENGTH(D-DYN) TO W-LEN.
           DISPLAY "EXCL-LEN=" W-LEN.
           DISPLAY "EXCL-NUM=[" R-NUM "]".
      *> ── (2) GR1 through a DYNAMIC LENGTH sending item ──
           MOVE "" TO D-DYN.
           MOVE D-DYN TO R-NUM.
           MOVE D-DYN TO R-NED.
           DISPLAY "ZL-NUM=[" R-NUM "]".
           DISPLAY "ZL-NED=[" R-NED "]".
           MOVE "77" TO D-DYN.
           MOVE D-DYN TO R-NUM.
           MOVE D-DYN TO R-NED.
           DISPLAY "NZ-NUM=[" R-NUM "]".
           DISPLAY "NZ-NED=[" R-NED "]".
      *> ── (3) GR1 through a zero-length FUNCTION result ──
           MOVE FUNCTION TRIM(W-BLANK) TO R-NUM.
           DISPLAY "FN-ZL=[" R-NUM "]".
           MOVE FUNCTION TRIM(W-FULL) TO R-NUM.
           DISPLAY "FN-NZ=[" R-NUM "]".
           GOBACK.
END PROGRAM PB425-ZERO-LEN-ITEM.
*>--- test
*> id: dynamic_length_figurative
*> rules: [GR-14.9.25.4-2, GR-14.9.25.4-8, RV-15.50.4-6]
*> accept: [2014]
*> portable: unverified
*>---
      *> DYNAMIC LENGTH figurative + count-1 PICTURE (P12 adversarial-review
      *> fixes). A figurative constant OTHER THAN `ALL literal` sends ONE
      *> character (ISO 8.3.3.6.4 GR3b), so MOVE SPACE/ZERO into a dynamic-
      *> length item yields length 1 (never 0); a figurative VALUE likewise
      *> initializes to length 1 (8.6.4). A zero-length literal "" is length 0.
      *> PIC X(01) is exactly one instance of X (13.18.19.3 SR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYN-LENGTH-FIGURATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC X(01) DYNAMIC LENGTH LIMIT IS 10.
       01 WS-V PIC X DYNAMIC LENGTH VALUE SPACE.
       01 WS-N PIC 9(2).
       PROCEDURE DIVISION.
       MAIN.
           MOVE SPACES TO WS-D.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "SP=" WS-N "[" WS-D "]".
           MOVE ZERO TO WS-D.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "ZE=" WS-N "[" WS-D "]".
           MOVE FUNCTION LENGTH(WS-V) TO WS-N.
           DISPLAY "VS=" WS-N "[" WS-V "]".
           MOVE "" TO WS-D.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "EM=" WS-N "[" WS-D "]".
           GOBACK.
END PROGRAM DYN-LENGTH-FIGURATIVE.
*>--- test
*> id: pb425-boolean-zero-length-to-numeric
*> rules: [GR-14.9.25.4-3]
*> portable: unverified
*>---
*> ⛔ THE COMPANION HALF OF §2023:14.9.25.4 GR3 (kb/Work PB425): the substitution moves the VALUE, never the
*> DIAGNOSTIC. GR3 makes a boolean zero-length literal "treated as if it were the figurative constant ZERO"
*> — a GENERAL rule about what is moved — while §2023:14.9.25.3 SR10 and Table 16 decide LEGALITY from the
*> category of the operand the programmer WROTE. Table 16's Boolean sending row gives "No" against a
*> Numeric / Numeric-edited receiving operand, so `MOVE B"" TO PIC 9(3)` is invalid at every edition that
*> has boolean literals, and COBOL0819 is the refusal. If the substitution were fed to the syntax
*> screens instead of applied after them, this row would read ZERO-into-numeric — a legal move — and the
*> compiler would accept source the standard forbids.
*> (Its mirror image is pinned on the positive side: tests/conformance/2002/pb425_zero_length_literal_move
*> compiles STRICT at 2002 and the same source compiles strict at 2023, where `MOVE SPACE TO PIC 9(3)` is
*> the §2023:14.9.25.3 SR5 removal COBOL0902 — SR5 names only figurative constants written in the source.)
*> Below 2002 the boolean literal itself is the rejection (COBOL0900, boolean-literal-2002), a different
*> rule, so 85 is deliberately not in the reject-at list.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB425-B-ZL-NUM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R-NUM PIC 9(3) VALUE 123.
PROCEDURE DIVISION.
MAIN.
    MOVE B"" TO R-NUM.
    DISPLAY R-NUM.
    STOP RUN.
*>--- test
*> id: move_group_overpunch
*> rules: [GR-14.9.25.4-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> CA28 (CONFORMANCE-FIX-QUEUE): a MOVE with a GROUP receiver is NOT an elementary move (ISO 14.9.25.4 GR4)
      *> — "no conversion of data from one form of internal representation to another"; GR6a's operational-sign
      *> drop applies only to valid elementary moves. So a signed-numeric elementary source keeps its DISPLAY
      *> overpunch image ('-123' -> '12L'). Pre-fix the sign was stripped, giving '123'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CA28.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3) VALUE -123.
       01 G.
          05 B PIC X(3).
       PROCEDURE DIVISION.
           MOVE A TO G.
           DISPLAY B.
           GOBACK.
END PROGRAM CA28.
*>--- test
*> id: pb3564-group-move-keeps-bit-filler-below-2002
*> rules: [GR-14.9.25.4-4]
*> portable: unverified
*>---
      *> The NEGATIVE below the introducing edition of conformance-suite/cases/14.9.25-MOVE/pb3564_group_move_keeps_bit_filler
      *> (and of its siblings in 13.18.1-ALIGNED, 13.18.60-USAGE and 14.9.20-INITIALIZE).  The filler bits PB3564 stores are 8.5.1.6.3's,
      *> and their antecedent is a data item of USAGE BIT - boolean data, which with the PICTURE symbol 1 is a COBOL-2002
      *> introduction.  Below 2002 the group is refused at its DATA DIVISION entry, so no bit run exists and no filler can.
      *> Witness for kb/Work PB3564.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3564NEG85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  G1-B PIC 1 USAGE BIT.
           05  G1-X PIC X.
       PROCEDURE DIVISION.
           MOVE "AB" TO G1
           DISPLAY "G1=[" G1 "]"
           STOP RUN.
*>--- test
*> id: pb3598-odo-bit-run-tail-below-2002
*> rules: [GR-14.9.25.4-4]
*> portable: unverified
*>---
      *> The NEGATIVE below the introducing edition of conformance-suite/cases/14.9.25-MOVE/
      *> pb3598_odo_bit_run_tail_travels_with_the_group.  The filler bits that case moves are 8.5.1.6.3's, and their antecedent is a
      *> data item of USAGE BIT - boolean data, which with the PICTURE symbol 1 is a COBOL-2002 introduction.  Below 2002 the
      *> table is refused at its DATA DIVISION entry, so no bit run exists and no filler can.
      *> Witness for kb/Work PB3598.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3598NEG85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NN PIC 9.
       01  G1.
           05  B1 PIC 1(2) USAGE BIT.
           05  T1 PIC 1(3) USAGE BIT OCCURS 1 TO 4 DEPENDING ON NN.
       PROCEDURE DIVISION.
           MOVE 1 TO NN
           MOVE "~" TO G1
           STOP RUN.
*>--- test
*> id: pb3598_odo_bit_run_tail_travels_with_the_group
*> rules: [GR-14.9.25.4-4]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3598 - THE IMPLICIT FILLER AFTER A RUN THAT HOLDS AN OCCURS DEPENDING BIT TABLE IS DATA OF THE GROUP AT EVERY
      *> COUNT.  ISO 8.5.1.6.3: the bit positions that complete the characters the bit items occupy ("as needed to increase the
      *> number of bits to fill an integral number of characters") are "implicitly described as a filler elementary bit data
      *> item", so a group MOVE writes them (14.9.25.4 GR4: the group is moved "exactly as if it were an alphanumeric to
      *> alphanumeric elementary move", whole characters) and the receiver reads them back.  The table is counted by NN, a
      *> data item OUTSIDE the groups, so ISO 13.18.38.4 GR8 a) applies to the receiving group: "only that part of the table area
      *> that is specified by the value of the data item referenced by data-name-1 at the start of the operation will be
      *> used" - the occurrences past the count keep their content.  The group's current extent is a whole number of
      *> characters, and the filler positions that end its last character are inside it.  At a count whose last character
      *> reaches past the maximum extent they lie beyond the last occurrence, in storage no occurrence owns, and the compiler
      *> kept them nowhere.  (Where the last character of a smaller count's extent reaches the first unused occurrence's storage,
      *> those bits are NOT filler: 8.5.1.6.3 puts the filler after "the last data item in a record", the table at its maximum, so
      *> they are an occurrence 13.18.38.4 GR8 a) leaves unused and 13.18.38.4 7) calls undefined.  These groups hold no dynamic-length
      *> item, so they are fixed-length groups (8.5.1.12.1) and the move is 14.9.25.4 GR4's alphanumeric move of whole characters; the
      *> variable-length group of pb3598_odo_bit_run_tail_variable_group moves by GR9 and keeps those bits.  Both conform.)
      *>
      *> HOW EACH LEG CAN FAIL.  Every value is read as a byte through FUNCTION ORD (byte + 1).  "~" is 0x7E = 01111110 and
      *> "z" is 0x7A = 01111010, so the senders and the receivers hold different filler.  A receiver with no storage for the
      *> positions past the maximum extent reads 125 where the rule requires 127 (leg C3: the last two positions of the
      *> second character).  Legs C1 and C2 are the controls that pass today (the groups here are ordinary ones, whose receiving
      *> store takes the last used character whole from the sender, and a count with no filler has nothing to lose).
      *>
      *> DERIVATION.  B PIC 1(2), T PIC 1(3) OCCURS 1 TO 4 DEPENDING ON NN: the maximum extent is 2 + 12 = 14 bits = 2 characters
      *> with 2 filler bits past T(4).
      *>   C1  NN = 1: the extent is 2 + 3 = 5 bits = one character, 3 filler bits.  The sender holds "~": B = 01, T(1) = 111,
      *>       filler = 110.  The receiver holds "z" (filler 010).  MOVE: the receiver's one character is "~" -> ORD 127.
      *>   C2  NN = 2: 2 + 6 = 8 bits, one character, no filler.  "~" -> ORD 127 in both.
      *>   C3  NN = 3: 2 + 9 = 11 bits = two characters, 5 filler bits: T(4)'s three positions and the two past the maximum.
      *>       The sender holds "~~": character 2 = 01111110 = T(3) 011, filler 11110.  The receiver reads "~~" -> ORD 127,127.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3598ODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NN PIC 9.
       01 G1.
          05 B1 PIC 1(2) USAGE BIT.
          05 T1 PIC 1(3) USAGE BIT OCCURS 1 TO 4 DEPENDING ON NN.
       01 G2.
          05 B2 PIC 1(2) USAGE BIT.
          05 T2 PIC 1(3) USAGE BIT OCCURS 1 TO 4 DEPENDING ON NN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO NN
           MOVE "~" TO G1
           MOVE "z" TO G2
           MOVE G1 TO G2
           DISPLAY "C1 " FUNCTION ORD(G1(1:1)) "," FUNCTION ORD(G2(1:1))
           MOVE 2 TO NN
           MOVE "~" TO G1
           MOVE "z" TO G2
           MOVE G1 TO G2
           DISPLAY "C2 " FUNCTION ORD(G1(1:1)) "," FUNCTION ORD(G2(1:1))
           MOVE 3 TO NN
           MOVE "~~" TO G1
           MOVE "zz" TO G2
           MOVE G1 TO G2
           DISPLAY "C3 " FUNCTION ORD(G1(1:1)) "," FUNCTION ORD(G1(2:1)) "," FUNCTION ORD(G2(1:1)) "," FUNCTION ORD(G2(2:1))
           GOBACK.
END PROGRAM PB3598ODO.
*>--- test
*> id: pb944-bit-group-to-numeric
*> rules: [GR-14.9.25.4-4]
*> portable: unverified
*>---
      *> kb/Work PB944 - THE BIT GROUP HALF OF 14.9.25.4 GR4's SECOND SENTENCE, MEASURED AS A REFUSAL.
      *> ISO 14.9.25.4 GR4 - "Bit group items and national group items are treated as elementary items in the
      *>   MOVE statement", and 13.18.29.4 GR1 b) makes a GROUP-USAGE BIT group an elementary boolean item of
      *>   PICTURE 1(m). So MOVE BG TO R-NUM is an ELEMENTARY move of a class-boolean sender, and 14.9.25.3
      *>   SR10's Table 16 gives the Boolean row "No" in the "Numeric, Numeric-edited" column: the statement is
      *>   refused at compile time, never run as a store of the group's storage byte.
      *> ⚠ PB944's own probe declared its BG WITHOUT a GROUP-USAGE clause, which by 13.18.29.4 GR3 makes it an
      *>   ALPHANUMERIC group, and GR4's group move of its storage byte into PIC 9(3) is conforming. This case
      *>   is the shape the note's rule actually governs. It is legal source at no edition: GROUP-USAGE is a
      *>   2002 introduction, and below it the entry is refused by the edition gate instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB944NEGBITNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N               PIC 9 VALUE 1.
       01 BG GROUP-USAGE BIT.
          05 BE           PIC 1 OCCURS 0 TO 8 DEPENDING ON N.
       01 R-NUM           PIC 9(3) VALUE 777.
       PROCEDURE DIVISION.
           MOVE BG TO R-NUM
           STOP RUN.
*>--- test
*> id: pb3564_group_move_keeps_bit_filler
*> rules: [GR-14.9.25.4-4, GR-14.9.20.4-5]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3564 - THE IMPLICIT FILLER BITS AFTER A USAGE BIT ITEM ARE DATA OF THEIR GROUP.
      *> ISO 8.5.1.6.3 (Alignment of data items of usage bit): after a bit item in an alphanumeric group the item that
      *> follows "is at the first bit position of the first available byte", and the bits skipped are generated "as
      *> needed to advance alignment to a required natural boundary for the next item within that group.  The filler
      *> bit positions are implicitly described as a filler elementary bit data item".  At the end of a record "as
      *> needed to increase the number of bits to fill an integral number of characters", described the same way.
      *> A filler item is storage of the group, so a group MOVE writes it and a DISPLAY, a comparison or a MOVE of the
      *> group reads it back.
      *> ISO 14.9.25.4 GR4: a group move "is treated exactly as if it were an alphanumeric to alphanumeric elementary
      *> move, except that there is no conversion of data from one form of internal representation to another", so the
      *> bytes the group receives are the bytes it holds: MOVE "AB" TO G1 then DISPLAY G1 shows AB.  Before the fix
      *> the filler had no storage, MOVE "AB" TO G1 stored 'A' as its first bit and zeros, and G1 read NUL,B.
      *> ISO 14.9.20.4 GR5 a) 2: INITIALIZE without the FILLER phrase leaves "elementary data items with an explicit or
      *> implicit FILLER clause" unchanged, and the implicit filler bits are such items.
      *>
      *> HOW EACH LEG CAN FAIL.  Every value is read as a byte through FUNCTION ORD (byte + 1) or through the bit item,
      *> so a filler that was dropped reads zero where the move put a one, and a filler that was reset by a neighbour's
      *> store reads wrong in L5.
      *>
      *> DERIVATIONS (high-order bit first; ORD of a byte is its value + 1):
      *>   L1  "A" = 0x41 = 0100 0001: G1-B is the first bit = 0, the other seven are the filler = 1000001.  "B" is G1-X.
      *>   L2  X"C1" = 1100 0001: G1-B = 1, filler 1000001.  ORD(0xC1) = 194; "B" = 0x42 -> ORD 67.
      *>   L3  MOVE G1 TO W2 copies the two bytes: 194, 67.  MOVE G1 TO G3 (a group of the same shape) the same; G3 = G1
      *>       holds, G1 = X"4142" does not (the first byte differs in its first bit and its filler).
      *>   L4  X"7E41FE42" in H (two bit runs with a character between): 0x7E = 0111 1110, so H-B1 = 01 then filler
      *>       111110; H-Y = "A"; 0xFE = 1111 1110, so H-B2 = 11 then filler 111110; H-Z = "B".
      *>       ORD: 0x7E = 127, "A" = 66, 0xFE = 255, "B" = 67.
      *>   L5  INITIALIZE H stores zeros in H-B1 and H-B2 and spaces in H-Y and H-Z and leaves the filler (GR5 a) 2):
      *>       00 111110 = 0x3E -> ORD 63; space = 0x20 -> ORD 33; again 63 and 33.
      *>   L6  G4 ends in a bit item: X"41FE" -> G4-X = "A", G4-B = 111 (the first three bits of 0xFE) and the five
      *>       trailing filler bits 11110 are the last item of the record (8.5.1.6.3), so the byte is 0xFE -> ORD 255.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3564MV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 G1-B PIC 1 USAGE BIT.
          05 G1-X PIC X.
       01 G3.
          05 G3-B PIC 1 USAGE BIT.
          05 G3-X PIC X.
       01 H.
          05 H-B1 PIC 1(2) USAGE BIT.
          05 H-Y PIC X.
          05 H-B2 PIC 1(2) USAGE BIT.
          05 H-Z PIC X.
       01 G4.
          05 G4-X PIC X.
          05 G4-B PIC 1(3) USAGE BIT.
       01 W2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO G1
           DISPLAY "L1 G1=[" G1 "] X=[" G1-X "] B=[" G1-B "]"
           MOVE X"C142" TO G1
           DISPLAY "L2 B=[" G1-B "] X=[" G1-X "] ORD=" FUNCTION ORD(G1(1:1)) "," FUNCTION ORD(G1(2:1))
           MOVE G1 TO W2
           MOVE G1 TO G3
           DISPLAY "L3 W2=" FUNCTION ORD(W2(1:1)) "," FUNCTION ORD(W2(2:1))
               " G3=" FUNCTION ORD(G3(1:1)) "," FUNCTION ORD(G3(2:1)) " B=[" G3-B "]"
           IF G3 = G1 DISPLAY "L3 group equal" ELSE DISPLAY "L3 group DIFFERENT" END-IF
           IF G1 = X"4142" DISPLAY "L3 literal equal" ELSE DISPLAY "L3 literal different" END-IF
           MOVE X"7E41FE42" TO H
           DISPLAY "L4 B1=[" H-B1 "] Y=[" H-Y "] B2=[" H-B2 "] Z=[" H-Z "] ORD="
               FUNCTION ORD(H(1:1)) "," FUNCTION ORD(H(2:1)) ","
               FUNCTION ORD(H(3:1)) "," FUNCTION ORD(H(4:1))
           INITIALIZE H
           DISPLAY "L5 ORD=" FUNCTION ORD(H(1:1)) "," FUNCTION ORD(H(2:1)) ","
               FUNCTION ORD(H(3:1)) "," FUNCTION ORD(H(4:1))
           MOVE X"41FE" TO G4
           DISPLAY "L6 X=[" G4-X "] B=[" G4-B "] ORD=" FUNCTION ORD(G4(2:1))
           GOBACK.
END PROGRAM PB3564MV.
*>--- test
*> id: pb4089_character_channel_into_redefines_alias
*> rules: [GR-14.9.25.4-4, GR-14.9.22.4-7]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> PB4089 review round 1 (R1-1) - a CHARACTER CHANNEL into the REDEFINING item of a pair of numeric items
      *>   reaches the storage both items name. The redefining item owns no storage of its own.
      *> cite.py --check 13.18.44.1 "The REDEFINES clause allows the same computer storage area to be described
      *>   by different data description entries." -> OK  13.18.44.1
      *> cite.py --check 14.9.25.4 "treated exactly as if it were an alphanumeric to alphanumeric elementary
      *>   move" -> OK  14.9.25.4 4)
      *> cite.py --check 14.9.22.4 "each properly matched occurrence of literal-1 is tallied (format 1) or
      *>   replaced by literal-3 (format 2)" -> OK  14.9.22.4 7)
      *> Derivation (each pair is read through a reference modification, which is an alphanumeric item over the
      *>   item's character positions, so no numeric reading intervenes):
      *>   A MOVE GR TO G2: GR is a group holding the characters WXYZ, so the move is an alphanumeric to
      *>     alphanumeric elementary move (GR4) with no conversion of data: G2 receives the characters WXYZ
      *>     whatever they are, and G1, which names the same storage area, reads WXYZ.
      *>   B INSPECT H2 REPLACING ALL "2" BY "X": H1 holds the characters 1234 and H2 names the same storage
      *>     area, so the one occurrence of "2" (position 2) is replaced (GR7, format 2): 1X34 through both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4089C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GR.
          05 GR-A PIC X(2) VALUE "WX".
          05 GR-B PIC X(2) VALUE "YZ".
       01 G1 PIC 9(4) VALUE 1234.
       01 G2 REDEFINES G1 PIC 9(4).
       01 H1 PIC 9(4) VALUE 1234.
       01 H2 REDEFINES H1 PIC 9(4).
       PROCEDURE DIVISION.
           MOVE GR TO G2
           DISPLAY "A[" G1(1:4) "/" G2(1:4) "]"
           INSPECT H2 REPLACING ALL "2" BY "X"
           DISPLAY "B[" H1(1:4) "/" H2(1:4) "]"
           GOBACK.
END PROGRAM PB4089C.
