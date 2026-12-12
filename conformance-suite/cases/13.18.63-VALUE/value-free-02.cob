*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb555-set-false-no-phrase
*> rules: [GR-13.18.63.4-20, SR-14.9.39.3-7]
*> portable: unverified
*>---
*> kb/Work PB555 — arm: ISO 14.9.39.3 SR7. "If the FALSE phrase is specified, the FALSE phrase shall
*> be specified in the VALUE clause of the data description entry for condition-name-1."
*> 14.9.39.4 GR7 places "the literal in the FALSE phrase of the VALUE clause associated with
*> condition-name-1" in the conditional variable; with no such phrase there is no value to place, and
*> the standard states no default — 13.18.63.4 GR20's NOTE 3 says so in terms ("The WHEN SET TO FALSE
*> phrase specifies just one of possibly many false values"), so the processor cannot choose one.
*> COBOL2049.
*> Refused from 2002 on (2002, 2014, 2023), each citing its own SR7. At 85 SET ... TO FALSE is itself a COBOL-2002
*> introduction (row set-condition-false-2002), so the edition gate COBOL0900 is the one refusal and the SR7 screen
*> stands down (kb/Work PB6356; pb6356-set-condition-false-without-phrase-gate-only pins the 85 leg).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB555C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CV PIC 9 VALUE 1.
   88 CN VALUE 1.
PROCEDURE DIVISION.
    SET CN TO FALSE.
    STOP RUN.
*>--- test
*> id: pb455_set_false_group_length
*> rules: [GR-13.18.63.4-20, SR-14.9.39.3-7, GR-14.9.39.4-7, FMT-13.18.63.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> !! GR6/GR7's TAIL: A GROUP CONDITIONAL VARIABLE'S LENGTH IS THE OCCURS CLAUSE'S, AND A
      *> ZERO-LENGTH ONE IS LEFT UNCHANGED.  kb/Work PB455 / PB561.
      *>
      *> ISO 14.9.39.4 GR7: "If the FALSE phrase is specified, the literal in the FALSE phrase of the
      *> VALUE clause associated with condition-name-1 is placed in the conditional variable according
      *> to the rules for the VALUE clause, except that when the conditional variable is an
      *> alphanumeric group item, bit group item, or national group item to which a table is
      *> subordinate, its length is determined as specified in 13.18.38, OCCURS clause. If the length
      *> of the conditional variable is zero, the SET statement leaves it unchanged."  GR6 states the
      *> SAME two sentences for the TRUE phrase, which is why one program witnesses both arms.
      *>
      *> Expected values, COMPUTED FROM THE STANDARD (not measured):
      *>   13.18.38.3 SR16 admits integer-1 = 0, so G's length runs 0..4 characters with N.
      *>   N = 4 -> the conditional variable is 4 characters; GR6 places literal-2 "AAAA" by the VALUE
      *>            clause's rules (13.18.63.3 SR4, an alphanumeric group item) -> G = "AAAA", and
      *>            8.8.4.5.3 GR2's relation over 8.8.4.2.7 makes G-ON TRUE.
      *>   N = 2 -> the conditional variable is 2 characters; GR7 places literal-4 "BBBB" by those same
      *>            rules, so the group receives it left-justified with the excess truncated on the
      *>            right (14.9.25.4 GR4) -> G = "BB".
      *>   N = 0 -> the length IS zero, so GR6's last sentence leaves the conditional variable
      *>            unchanged; restoring N = 2 must therefore still show the "BB" the FALSE store left.
      *>
      *> The FALSE phrase and SET condition-name TO FALSE are a COBOL-2002 introduction (constructs.json
      *> rows value-false-phrase-2002 / set-condition-false-2002), which is why this program lives in
      *> the 2002 corpus; negative/pb555-set-false-below-2002 pins the edge below it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB455GRPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N               PIC 9 VALUE 4.
       01  G.
           88  G-ON        VALUE "AAAA" WHEN SET TO FALSE "BBBB".
           05  E           PIC X OCCURS 0 TO 4 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 4 TO N
           SET G-ON TO TRUE
           DISPLAY "T4=[" G "]"
           IF G-ON DISPLAY "ON4=yes" ELSE DISPLAY "ON4=no" END-IF
           MOVE 2 TO N
           SET G-ON TO FALSE
           DISPLAY "F2=[" G "]"
           IF G-ON DISPLAY "ON2=yes" ELSE DISPLAY "ON2=no" END-IF
           MOVE 0 TO N
           SET G-ON TO TRUE
           MOVE 2 TO N
           DISPLAY "Z2=[" G "]"
           MOVE 0 TO N
           SET G-ON TO FALSE
           MOVE 2 TO N
           DISPLAY "Z3=[" G "]"
           DISPLAY "DONE"
           GOBACK.
END PROGRAM PB455GRPL.
*>--- test
*> id: pb207-bit-group-level-value
*> rules: [GR-13.18.63.4-5]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR14: "If a VALUE clause is specified at the group level, subordinate items within that
      *> group shall not be described with a JUSTIFIED or SYNCHRONIZED clause, and all data items subordinate to
      *> an alphanumeric group item shall be explicitly or implicitly described with usage DISPLAY."
      *> G carries no GROUP-USAGE clause, is not strongly typed and is not a variable-length group, so it IS an
      *> alphanumeric group item (13.18.29.4 GR3), and B1 is USAGE BIT - 13.18.60.4 GR5: "The USAGE BIT clause
      *> specifies that bits shall be used to represent a boolean data item."  Not DISPLAY, so not conforming.
      *> ⛔ WHAT THIS FIXTURE PINS IS THE ATTRIBUTION.  Until kb/Work PB207 landed, this program was rejected
      *> with COBOL0899 - "the 13.18.63.4 GR5 area deposit for a bit-packed group is not yet implemented" -
      *> because the PB207 staging screened on DataItem.HasBitDescendant and sat in FRONT of the SR14 arm.  The
      *> program is not a compiler gap; it is non-conforming source, and telling a programmer otherwise sends
      *> them to wait for a feature instead of to their own declaration.  The CONFORMING half of that same
      *> screen - a GROUP-USAGE BIT group, whose members ARE usage bit by 13.18.29.3 SR2 and which 13.18.63.3 SR14's
      *> alphanumeric scoping therefore does not reach - is implemented and pinned by the positive golden
      *> conformance-suite/cases/13.18.63-VALUE/pb207_bit_group_value.cob.
      *> MEASURED AT ALL FOUR EDITIONS: COBOL1702 is reported at every one.  At --std 85 the boolean-data
      *> gate COBOL0900 is reported ALONGSIDE it, not instead of it - a syntax rule the standard has
      *> carried since 1985 does not stop applying because the item's usage is a later introduction.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB207N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G VALUE "AB".
          05 B1 PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY B1
           STOP RUN.
*>--- test
*> id: pb207_bit_group_value
*> rules: [GR-13.18.63.4-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB207 - the 13.18.63.4 GR5 group-VALUE AREA of a BIT GROUP, in BOOLEAN POSITIONS.
      *> 13.18.29.4 GR1 a) makes a GROUP-USAGE BIT group "a bit group and also a bit data item; its class and
      *> category are boolean", and GR1 b) describes it "as though it were an elementary data item of usage bit
      *> and class and category boolean described with PICTURE 1(m), where m is the bit length of the group".
      *> So GR5's "the group area is initialized without consideration for the individual elementary or group
      *> items contained within this group" deposits m BOOLEAN POSITIONS, laid out by the 8.5.1.6.3 walk - not
      *> the ceil(m/8) CHARACTERS the group occupies.  13.18.63.3 SR13 admits the operand (a boolean literal is
      *> "of the same category as the group item"); SR10 caps it at "the size of the group item", so no leg here
      *> writes a literal longer than its group.
      *> GR7 sends the literal through 14.6.8, and the arm is the RECEIVING category's: 14.6.8.6 for category
      *> boolean - "transferred ... into the corresponding boolean positions of the receiving data item, with
      *> ZERO FILL or truncation to the right".  ZERO, not the space 14.6.8.5 gives an alphanumeric area; leg 3
      *> is the leg that tells the two arms apart.
      *> BEFORE: every program below was REFUSED by name (COBOL0899).  Before that refusal the multi-member
      *> shape CRASHED the compiler (ArgumentOutOfRangeException out of GroupValueSlicer.SliceInit, slicing a
      *> 1-character area for two members that each occupy ceil(2/8) = 1 character) and the single-member shape
      *> stored ONE boolean position where the literal has four.
      *> EVERY VALUE-BEARING LEG IS PAIRED WITH ITS MEMBER-WISE CONTROL (the byte-identical group whose members
      *> carry their own VALUEs instead).  The claim is not "some bits came out" but "the group-level VALUE and
      *> the member-wise spelling of the same storage give the SAME answer" - a control that drifts is the
      *> failure this file exists to catch.
      *> EXPECTED VALUES, COMPUTED FROM THE SPEC BEFORE THE CONFIRMING RUN.  m is 8.5.1.6.3's cursor walk: a
      *> bit item "immediately following an elementary bit data item or bit group item of the same level" goes
      *> at the next bit position (the only byte-sharing case); any other goes at "the first bit position of the
      *> first available byte"; and the NOTE under the trailing-filler rule excludes "a record that is entirely
      *> a bit group", so a bit group keeps its EXACT extent.
      *>   1  BGA m=4  area B"1010"           -> A1=10  A2=10
      *>   2  BGB m=4  area B"1010"           -> B1=1010
      *>   3  BGC m=6  area B"11" -> 110000   -> E1=110 E2=000      (14.6.8.6 zero fill)
      *>   4  BGE m=5  ALL B"10" -> 10101     -> F1=101 F2=01       (8.3.3.6.4 GR2 repeat + right truncate)
      *>   5  BGF m=6  area B"110010"         -> G1=11 G2=0010 (G2A=00 G2B=10)   nested bit group
      *>   6  BGG m=6  area B"110100"         -> H1(1)=11 H1(2)=01 H1(3)=00      (GR9, every occurrence)
      *>   7  BGH m=8  area B"11010010"       -> J1=1101 J2=0010; the PACKED byte is 0xD2 = 210, so
      *>                                         FUNCTION ORD of the REDEFINES view is 210 + 1 = 211
      *>   8  BGJ m=10 area B"1100000011"     -> L1=11 L2=11; L2 is ALIGNED, so it is NOT at the
      *>                                         next bit position and starts at the next BYTE - bits 2..7 are
      *>                                         8.5.1.6.3 implicit filler and LENGTH(BGJ) is 10, not 4.
      *>   9  NGA m=2  area N"AB"           -> M1=A M2=B        (13.18.29.4 GR2 b), as-if PICTURE N(m))
      *>  10  NGB m=2  area N"A" -> "A "     -> M3=A M4=space    (14.6.8.5 SPACE fill - the other GR7 arm)
      *>  12  TG  m=10 area B"1100000011"    -> T1=11 T2=11; TWO runs, each packed at its own byte boundary,
      *>                                         so both bytes are 11000000 = 0xC0 and FUNCTION ORD is 193.
      *> EDITIONS - MEASURED, not assumed.  GROUP-USAGE and boolean data are COBOL-2002 introductions
      *> (constructs.json group-usage-2002 / boolean-data-2002); this file's output is byte-identical at
      *> --std 2002, 2014 and 2023, and at --std 85 every leg is refused COBOL0900.  The area rule changes
      *> what a VALUE deposits, never the edition gate, so the corpus keeps ONE copy.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB207GV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> 1 - the note's shape: two same-level members SHARING one byte (8.5.1.6.3 rule 1).
       01 BGA GROUP-USAGE BIT VALUE B"1010".
          05 A1 PIC 1(2).
          05 A2 PIC 1(2).
       01 CTA GROUP-USAGE BIT.
          05 A1C PIC 1(2) VALUE B"10".
          05 A2C PIC 1(2) VALUE B"10".
      *> 2 - ONE member, the half that used to store a single boolean position.
       01 BGB GROUP-USAGE BIT VALUE B"1010".
          05 B1 PIC 1(4).
       01 CTB GROUP-USAGE BIT.
          05 B1C PIC 1(4) VALUE B"1010".
      *> 3 - the literal SHORTER than the area: 14.6.8.6 zero fill to the right.
       01 BGC GROUP-USAGE BIT VALUE B"11".
          05 E1 PIC 1(3).
          05 E2 PIC 1(3).
       01 CTC GROUP-USAGE BIT.
          05 E1C PIC 1(3) VALUE B"110".
          05 E2C PIC 1(3) VALUE B"000".
      *> 4 - ALL literal-1: 8.3.3.6.4 GR2 repeats it to the area width and truncates from the right.
       01 BGE GROUP-USAGE BIT VALUE ALL B"10".
          05 F1 PIC 1(3).
          05 F2 PIC 1(2).
       01 CTE GROUP-USAGE BIT.
          05 F1C PIC 1(3) VALUE B"101".
          05 F2C PIC 1(2) VALUE B"01".
      *> 5 - a NESTED bit group: 13.18.29.3 SR2 makes it GROUP-USAGE BIT too, and it is a "bit group item
      *> immediately following ... an elementary bit data item of the same level", so it starts at bit 2.
       01 BGF GROUP-USAGE BIT VALUE B"110010".
          05 G1 PIC 1(2).
          05 G2.
             10 G2A PIC 1(2).
             10 G2B PIC 1(2).
       01 CTF GROUP-USAGE BIT.
          05 G1C PIC 1(2) VALUE B"11".
          05 G2C.
             10 G2AC PIC 1(2) VALUE B"00".
             10 G2BC PIC 1(2) VALUE B"10".
      *> 6 - a TABLE: 13.18.63.4 GR9 gives every occurrence its own positions, the stride being the
      *> per-occurrence BIT extent.
       01 BGG GROUP-USAGE BIT VALUE B"110100".
          05 H1 PIC 1(2) OCCURS 3.
      *> 7 - the CHARACTER-IMAGE lane: a REDEFINES view makes BGH a shared-storage class, so its backing is
      *> seeded by GroupImageCodec.ImageInitOf from the SAME area rule and read back at BYTE level.
      *> (13.18.63.3 SR12 bars a VALUE in the redefinING entry, never in the redefined one.)
       01 BGH GROUP-USAGE BIT VALUE B"11010010".
          05 J1 PIC 1(4).
          05 J2 PIC 1(4).
       01 RVH REDEFINES BGH PIC X(1).
       01 KG GROUP-USAGE BIT.
          05 J1C PIC 1(4) VALUE B"1101".
          05 J2C PIC 1(4) VALUE B"0010".
       01 RVK REDEFINES KG PIC X(1).
      *> 8 - a member that is NOT placed at the next bit position: an ALIGNED clause (13.18.1.4 GR1, "aligned on the
      *> first bit of the first available byte boundary") sends it to 8.5.1.6.3's "first bit position of the first
      *> available byte", so the group is 10 bits, not 4.  (This leg used to spell the same layout with members of
      *> ONE group at two level-numbers, 05 and 03, which 8.5.1.3.2 forbids: "All items that are immediately
      *> subordinate to a given group item shall be described using numerically equal level-numbers" - kb/Work PB1246.)
       01 BGJ GROUP-USAGE BIT VALUE B"1100000011".
          05 L1 PIC 1(2).
          05 L2 PIC 1(2) ALIGNED.
       01 CTJ GROUP-USAGE BIT.
          05 L1C PIC 1(2) VALUE B"11".
          05 L2C PIC 1(2) ALIGNED VALUE B"11".
      *> 9 / 10 - the OTHER arm of GR7's 14.6.8 dispatch, so the branch cannot drift: a NATIONAL group is
      *> 13.18.29.4 GR2 b)'s as-if PICTURE N(m), category national, and 14.6.8.5 gives it SPACE fill - not the
      *> boolean zero leg 3 pins.  One rule, two receiving categories, both measured.
       01 NGA GROUP-USAGE NATIONAL VALUE N"AB".
          05 M1 PIC N(1).
          05 M2 PIC N(1).
       01 CTN GROUP-USAGE NATIONAL.
          05 M1C PIC N(1) VALUE N"A".
          05 M2C PIC N(1) VALUE N"B".
       01 NGB GROUP-USAGE NATIONAL VALUE N"A".
          05 M3 PIC N(1).
          05 M4 PIC N(1).
      *> 12 - a TWO-RUN bit group that is ALSO a REDEFINES canonical.  Its compile-time image seed composes the
      *> WHOLE 10-bit area and packs once; PhysicalModel's runtime AsImage() packs each 8.5.1.6.3 RUN separately
      *> and concatenates.  The two agree only because rule 2 starts every run at a byte boundary, which is the
      *> assumption the seed rests on - so it is asserted, not argued.
       01 TG GROUP-USAGE BIT VALUE B"1100000011".
          05 T1 PIC 1(2).
          05 T2 PIC 1(2) ALIGNED.
       01 TV REDEFINES TG PIC X(2).
       01 TC GROUP-USAGE BIT.
          05 U1 PIC 1(2) VALUE B"11".
          05 U2 PIC 1(2) ALIGNED VALUE B"11".
       01 UV REDEFINES TC PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
      *> ===== 1 - two same-level members sharing a byte =====
           DISPLAY "A1=[" BGA "] [" A1 "][" A2 "]".
           DISPLAY "A1C=[" CTA "] [" A1C "][" A2C "]".
           DISPLAY "A1L=" FUNCTION LENGTH(BGA) " " FUNCTION
             BYTE-LENGTH(BGA).
      *> ===== 2 - one member =====
           DISPLAY "A2=[" BGB "] [" B1 "]".
           DISPLAY "A2C=[" CTB "] [" B1C "]".
      *> ===== 3 - zero fill to the right (14.6.8.6), NOT space fill =====
           DISPLAY "A3=[" BGC "] [" E1 "][" E2 "]".
           DISPLAY "A3C=[" CTC "] [" E1C "][" E2C "]".
      *> ===== 4 - ALL literal-1 repeated to the width =====
           DISPLAY "A4=[" BGE "] [" F1 "][" F2 "]".
           DISPLAY "A4C=[" CTE "] [" F1C "][" F2C "]".
      *> ===== 5 - a nested bit group takes its own window of the area =====
           DISPLAY "A5=[" BGF "] [" G1 "][" G2 "] [" G2A "][" G2B "]".
           DISPLAY "A5C=[" CTF "] [" G1C "][" G2C "] [" G2AC "][" G2BC
             "]".
      *> ===== 6 - every occurrence takes its own positions =====
           DISPLAY "A6=[" BGG "] [" H1(1) "][" H1(2) "][" H1(3) "]".
      *> ===== 7 - the character-image lane, read as BYTES through the view =====
           DISPLAY "A7=[" BGH "] [" J1 "][" J2 "] " FUNCTION ORD(RVH).
           DISPLAY "A7C=[" KG "] [" J1C "][" J2C "] " FUNCTION ORD(RVK).
      *> ===== 8 - a differently-levelled member starts at the next byte =====
           DISPLAY "A8=[" BGJ "] [" L1 "][" L2 "]".
           DISPLAY "A8C=[" CTJ "] [" L1C "][" L2C "]".
           DISPLAY "A8L=" FUNCTION LENGTH(BGJ) " " FUNCTION
             BYTE-LENGTH(BGJ).
      *> ===== the area is a RECEIVING field, not a constant: a store into one member leaves the others =====
      *> (14.6.8.6 "into the corresponding boolean positions of the receiving data item").
           MOVE B"01" TO A1.
           DISPLAY "A9=[" BGA "] [" A1 "][" A2 "]".
      *> ===== 9 / 10 - the national arm keeps 14.6.8.5's SPACE fill =====
           DISPLAY "A10=[" NGA "] [" M1 "][" M2 "]".
           DISPLAY "A10C=[" CTN "] [" M1C "][" M2C "]".
           DISPLAY "A11=[" NGB "] [" M3 "][" M4 "]".
      *> ===== 12 - the seed's one Pack over the whole extent = the runtime's Pack per run =====
           DISPLAY "A12=[" TG "] [" T1 "][" T2 "] "
             FUNCTION ORD(TV(1:1)) " " FUNCTION ORD(TV(2:1)).
           DISPLAY "A12C=[" TC "] [" U1 "][" U2 "] "
             FUNCTION ORD(UV(1:1)) " " FUNCTION ORD(UV(2:1)).
           GOBACK.
END PROGRAM PB207GV.
*>--- test
*> id: pb577_odo_value_initialize
*> rules: [GR-13.18.63.4-6, GR-13.18.63.4-9]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB577 — ISO 13.18.63.4 GR6 and GR9 at the OTHER occasion the VALUE clause takes effect on:
      *> GR4c's second bullet, "during the execution of an INITIALIZE statement". Before kb/Work PB393 this whole
      *> surface ABORTED - `INITIALIZE <group containing an occurs-depending table>` reached a runtime
      *> NotImplementedCobolFeatureException at all four editions - so no golden could exist; the sibling
      *> conformance:cases/13.18.63-VALUE/pb577_odo_value_initial_state carries GR4c's FIRST bullet. The TO VALUE phrase is
      *> COBOL-2002 (the edition floor is witnessed by conformance:cases/14.9.20-INITIALIZE/pb420-initialize-float-to-value-85).
      *> Every expected value below is derived from the rules, not measured:
      *>   L1 GR9, "causes EVERY occurrence of the associated data item to be assigned the specified value", at
      *>      this occasion: N1 is OUTSIDE S1 and holds 2, so 14.9.20.4 GR8 ("the number of occurrences
      *>      initialized is determined by the rules of the OCCURS clause for a receiving data item") reaches
      *>      13.18.38.4 GR8a, "only that part of the table area that is specified by the value of the data item
      *>      referenced by data-name-1 AT THE START OF THE OPERATION will be used" - occurrences 1 and 2.
      *>   L2 ⚖ DETERMINATION D-ODO1 (docs/CONFORMANCE.md §3): the same statement leaves occurrence 5 untouched.
      *>      13.18.63.4 GR6's maximum-pretence governs the occasions on which no statement supplies a count;
      *>      14.9.20.4 GR8 is the more specific rule for how many occurrences an INITIALIZE statement
      *>      initializes, and it is the one that answers here. T1(5) therefore keeps the dirtying MOVE's ZZ.
      *>   L3 The OTHER quadrant of 13.18.38.4 GR8: N2 is INSIDE S2, and S2 is a receiving operand, so GR8b's
      *>      "If the group is a receiving operand, the maximum length of the group will be used" gives all five
      *>      occurrences - and GR6's last sentence, "If a VALUE clause is associated with the data item
      *>      referenced by a DEPENDING phrase, that value is considered to be placed in the data item AFTER the
      *>      occurs-depending table is initialized", is why N2 reads 2 while the table beside it carries five.
      *>      Reading N2 BEFORE it is re-raised is what makes this a witness of the order rather than a DERIVATION.
      *>   L4 GR6 case c, "a data item that is subordinate to an occurs-depending table", at this occasion.
      *>   L5 GR9's SECOND named arm, "an entry that is SUBORDINATE to an OCCURS clause", at this occasion -
      *>      the arm conformance:cases/13.18.63-VALUE/table_value_occurs cannot reach, because all three of its elements carry
      *>      their own OCCURS clause. Every occurrence, not just the first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB577OIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9 VALUE 2.
       01 S1.
          05 T1 PIC X(2) OCCURS 1 TO 5 DEPENDING ON N1 VALUE "AB".
       01 S2.
          05 N2 PIC 9 VALUE 2.
          05 T2 PIC X(2) OCCURS 1 TO 5 DEPENDING ON N2 VALUE "CD".
       01 N3 PIC 9 VALUE 2.
       01 S3.
          05 T3 OCCURS 1 TO 5 DEPENDING ON N3.
             10 A3 PIC X(2) VALUE "EF".
             10 B3 PIC 9 VALUE 4.
       01 R9.
          05 G9 OCCURS 3.
             10 A9 PIC X(2) VALUE "XY".
             10 B9 PIC 9 VALUE 7.
       PROCEDURE DIVISION.
           MOVE 5 TO N1
           MOVE "ZZ" TO T1(1)
           MOVE "ZZ" TO T1(2)
           MOVE "ZZ" TO T1(5)
           MOVE 2 TO N1
           INITIALIZE S1 ALL TO VALUE
           DISPLAY "L1 OUT-CUR 1=[" T1(1) "] 2=[" T1(2) "]"
           MOVE 5 TO N1
           DISPLAY "L2 OUT-MAX 5=[" T1(5) "]"
           MOVE 5 TO N2
           MOVE "ZZ" TO T2(1)
           MOVE "ZZ" TO T2(5)
           MOVE 9 TO N2
           INITIALIZE S2 ALL TO VALUE
           DISPLAY "L3 IN-N2=" N2
           MOVE 5 TO N2
           DISPLAY "L3 IN-MAX  1=[" T2(1) "] 5=[" T2(5) "]"
           MOVE "ZZ" TO A3(1)
           MOVE 9 TO B3(1)
           INITIALIZE S3 ALL TO VALUE
           DISPLAY "L4 SUB     1=[" A3(1) B3(1) "]"
           MOVE "ZZ" TO A9(3)
           MOVE 9 TO B9(3)
           INITIALIZE R9 ALL TO VALUE
           DISPLAY "L5 G9-ARM2 1=[" A9(1) B9(1) "] 3=[" A9(3) B9(3) "]"
           GOBACK.
END PROGRAM PB577OIN.
*>--- test
*> id: pb876_national_value_bwz_zero_contrast
*> rules: [GR-13.18.63.4-7, GR-13.18.63.4-8]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB876 - GR8's contrasts on a USAGE NATIONAL numeric-edited item (13.18.63.4 GR8: the BLANK WHEN
      *> ZERO clause has no effect on initialization when the VALUE literal is alphanumeric or national). The same
      *> picture initialized by a national literal N"0000" shows 0000, while VALUE ZERO and VALUE 0 are the numeric
      *> zero (13.18.63.3 SR6, a numeric literal for a numeric-edited item, COBOL-2023 - Annex E.3.3 item 43) and
      *> BLANK WHEN ZERO applies, giving spaces; VALUE 12 shows the mask is live.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB876ZER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC ZZZ9 BLANK WHEN ZERO USAGE NATIONAL VALUE N"0000".
       01 E2 PIC ZZZ9 BLANK WHEN ZERO USAGE NATIONAL VALUE ZERO.
       01 E3 PIC ZZZ9 BLANK WHEN ZERO USAGE NATIONAL VALUE 0.
       01 E4 PIC ZZZ9 BLANK WHEN ZERO USAGE NATIONAL VALUE 12.
       PROCEDURE DIVISION.
           DISPLAY "E1=[" E1 "] E2=[" E2 "] E3=[" E3 "] E4=[" E4 "]".
           GOBACK.
END PROGRAM PB876ZER.
*>--- test
*> id: pb876_national_value_no_editing_bwz_inert
*> rules: [GR-13.18.63.4-7, GR-13.18.63.4-8]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB876 - the NATIONAL leg of 13.18.63.4 GR7 and GR8.
      *> GR7: "Each literal is aligned in the associated data item in accordance with 14.6.8 ... except that
      *> initialization is not affected by a JUSTIFIED clause and no editing takes place." So a VALUE literal that
      *> reaches a national-edited item is placed positionally and the B insertion character is NOT applied, where
      *> the MOVE control below (identical picture) edits it: N"ABCDE" through PIC NNBNN reads AB CD.
      *> GR8: "When a numeric-edited data description includes the BLANK WHEN ZERO clause and the VALUE clause uses
      *> either an alphanumeric or national literal, the BLANK WHEN ZERO clause has no effect on initialization."
      *> A national literal needs a numeric-edited item of usage national (8.5.2.1 Table 2). N"0000" therefore
      *> displays 0000, where the MOVE control of a zero (BLANK WHEN ZERO in effect) displays spaces, and
      *> N"  12" is placed as written. National items are shown through the alphanumeric image of DISPLAY.
      *> DISPLAY-OF's argument-1 "shall be of class national" (15.26.3 rule 1), and Table 2 puts a numeric-edited
      *> item of usage national in class national, so DISPLAY-OF(E5) is legal and returns the item's characters.
      *> Introduced in COBOL-2002 (USAGE NATIONAL and the national literal).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB876NAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NE PIC NNBNN USAGE NATIONAL VALUE N"ABCDE".
       01 NE2 PIC NNBNN USAGE NATIONAL.
       01 E1 PIC ZZZ9 BLANK WHEN ZERO USAGE NATIONAL VALUE N"0000".
       01 E5 PIC ZZZ9 BLANK WHEN ZERO USAGE NATIONAL VALUE N"  12".
       01 E6 PIC ZZZ9 BLANK WHEN ZERO USAGE NATIONAL.
       01 NUMZ PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
           MOVE N"ABCDE" TO NE2.
           MOVE NUMZ TO E6.
           DISPLAY "NE=[" NE "] MOVE=[" NE2 "]".
           DISPLAY "E1=[" E1 "] E5=[" E5 "] MOVE=[" E6 "]".
           DISPLAY "DISPLAY-OF=[" FUNCTION DISPLAY-OF(E5) "]".
           GOBACK.
END PROGRAM PB876NAT.
*>--- test
*> id: table_value_occurs
*> rules: [GR-13.18.63.4-9]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:13.18.63.4 GR 9 — a VALUE clause on (or subordinate to) an OCCURS clause initializes EVERY
      *> occurrence to the value (the COBOL-2002 table-format VALUE clause; COBOL-85 prohibited it). Covers a
      *> numeric element, a signed/scaled element, and a character element — every occurrence must carry the value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TBLVALUE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 N PIC 9(3)    OCCURS 3 VALUE 7.
          05 D PIC S9(2)V9 OCCURS 2 VALUE 1.5.
          05 C PIC X(3)    OCCURS 2 VALUE "AB".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "N=" N(1) "," N(2) "," N(3).
           DISPLAY "D=" D(1) "," D(2).
           DISPLAY "C=" C(1) "," C(2).
           GOBACK.
END PROGRAM TBLVALUE.
*>--- test
*> id: pb184-group-value-strong-subject
*> rules: [SR-13.18.63.3-1]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR1: "The subject of the entry shall not be a strongly-typed group item or a
      *> variable-length group."  GS is described with a TYPE clause referencing a type declaration specifying
      *> the STRONG phrase, so it is a strongly-typed group item (8.5.3.1, first bullet), and it specifies a
      *> group-level VALUE clause.
      *> ⛔ WHY SR1 IS PART OF THE SAME SCREEN AND NOT A LATER ONE: it is what keeps SR14's second conjunct
      *> honest.  13.18.29.4 GR3 makes a group an ALPHANUMERIC group item only when no GROUP-USAGE clause is
      *> specified or implied AND it "is not strongly typed and is not a variable-length group".  With SR1
      *> unenforced this program drew COBOL1702 naming SR14 - a rule 13.18.29.4 GR3 says does not reach a
      *> strongly-typed group at all.  The right answer is one verdict against the rule the source violates.
      *> Twin: pb184-group-value-variable-length-subject covers SR1's other shape.
      *> Edition band: STRONG TYPEDEF is COBOL-2002, so 85 rejects the declaration itself (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB184N5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST IS TYPEDEF STRONG.
          05 SX PIC X(2).
          05 SY PIC X(2).
       01 GS TYPE ST VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY SX OF GS
           STOP RUN.
*>--- test
*> id: pb184-group-value-variable-length-subject
*> rules: [SR-13.18.63.3-1]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR1, SECOND SHAPE: "The subject of the entry shall not be a strongly-typed group item
      *> or a variable-length group."  8.5.1.12.1 defines the term: "A variable-length group is a group item
      *> whose data description has at least one dynamic-length elementary item or dynamic-capacity table as a
      *> subordinate item."  GV has a dynamic-capacity table subordinate to it and specifies a group-level
      *> VALUE clause.
      *> ⛔ NOT an occurs-depending group.  8.5.1.12.1 names dynamic-LENGTH elementary items and
      *> dynamic-CAPACITY tables only; an OCCURS ... DEPENDING ON group is a fixed-length group whose size is
      *> its maximum, so `01 GV VALUE "ABCDE". 05 GB PIC 9(4) COMP OCCURS 1 TO 5 DEPENDING ON NN.` is still an
      *> alphanumeric group item and still draws the SR14 usage verdict, not this one.  The distinction was
      *> measured on both shapes before the predicate was written.
      *> Twin: pb184-group-value-strong-subject covers SR1's other shape.
      *> Edition band: OCCURS ... DYNAMIC CAPACITY is COBOL-2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB184N6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GV VALUE "ABCDE".
          05 GB PIC X OCCURS DYNAMIC CAPACITY IN GCAP FROM 1 TO 5.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY GCAP
           STOP RUN.
*>--- test
*> id: pb2517-group-value-in-nested-type-of-strong-record
*> rules: [SR-13.18.63.3-1]
*> portable: unverified
*>---
      *> kb/Work PB2517, the nested arm.  ISO 13.18.63.3 SR1: "The subject of the entry shall not be a
      *> strongly-typed group item or a variable-length group."  WEAKT is a WEAK type declaration whose group G
      *> carries a VALUE: referenced from an ordinary record it is legal.  STRONGREC is a STRONG declaration
      *> containing a WEAKT member H, and R is described with a TYPE clause that references STRONGREC.  H is
      *> "subordinate to a group item described with the TYPE clause that references a type declaration specifying
      *> the STRONG phrase" (8.5.3.1, second case), so R.H.G -- two TYPE clauses deep -- is a strongly-typed
      *> group item that carries the VALUE (13.18.58.4 GR3).  The strength is composed by R's TYPE clause, not by
      *> the nearest one (H's, which references a weak declaration), so the verdict is anchored at R.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2517N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WEAKT IS TYPEDEF.
          05 G VALUE "AB".
             10 A PIC X.
             10 B PIC X.
       01 STRONGREC IS TYPEDEF STRONG.
          05 H TYPE WEAKT.
       01 R TYPE STRONGREC.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY A OF R
           STOP RUN.
*>--- test
*> id: pb2517-group-value-in-strong-type-reference
*> rules: [SR-13.18.63.3-1]
*> portable: unverified
*>---
      *> kb/Work PB2517.  ISO 13.18.63.3 SR1: "The subject of the entry shall not be a strongly-typed group item
      *> or a variable-length group."  U is a type declaration with the STRONG phrase and G, inside it, carries a
      *> group-level VALUE.  The declaration alone conforms: a type is a template (8.5.3.1) and G, inside the template,
      *> is not a typed item.  V is described with a TYPE clause that references U, so V is strongly typed, and
      *> V.G is "subordinate to a group item described with the TYPE clause that references a type declaration
      *> specifying the STRONG phrase" (8.5.3.1, second case), i.e. a strongly-typed group item.  13.18.58.4 GR3
      *> gives V.G the VALUE ("All other data description clauses and subordinate data descriptions are assumed by
      *> data defined using the type-name"), so V.G is a strongly-typed group item that is the subject of a VALUE
      *> entry: SR1 is violated, and only the reference composes it.  The screen used to skip every entry whose
      *> VALUE was assumed, on the ground that the template had answered for it -- true of SR13 and SR14, false
      *> of SR1.  Twin: pb184-group-value-strong-subject (the VALUE written on the TYPE entry itself).
      *> Edition band: STRONG TYPEDEF is COBOL-2002, so 85 rejects the declaration itself (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2517N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U IS TYPEDEF STRONG.
          05 G VALUE "AB".
             10 A PIC X.
             10 B PIC X.
       01 V TYPE U.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY A OF V
           STOP RUN.
