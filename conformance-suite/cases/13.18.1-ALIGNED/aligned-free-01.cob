*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb487_aligned_bit_layout
*> rules: [GR-13.18.1.4-1, GR-13.18.1.4-2, GR-13.18.1.4-3, FMT-13.16.2, FMT-13.18.1.2, GR-13.18.60.4-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 13.18.1 ALIGNED clause (kb/Work PB487) - the clause had NO grammar rule anywhere in the frontend
      *> and was swallowed by the 13.16.2 vendor-extension catch-all, so it was ACCEPTED and INERT: the bit
      *> group below occupied ONE byte with or without it.  Every value here is derived from the standard.
      *>
      *> 13.18.1.4 GR1: "An ALIGNED clause causes the subject of the entry to be aligned on the first bit of
      *> the first available byte boundary.  Implicit filler bits may be generated to complete the assignment
      *> of bits as described in 8.5.1.6.3."
      *> 13.18.1.4 GR2: "An ALIGNED clause specified for a multiple-occurrence data item applies to each
      *> occurrence of that item."
      *> 8.5.1.6.3, rule 1: without ALIGNED, "an elementary bit data item immediately following an elementary
      *> bit data item ... of the same level" is placed "at the next bit position in storage"; rule 4: a
      *> trailing bit item in an alphanumeric group is padded "to fill an integral number of characters".
      *> 15.50.4 r9: FUNCTION LENGTH rounds a non-integral occupancy "to the next larger integer value".
      *>
      *> DERIVATIONS (8 bits per character position - the 8.1.2 implementor choice, CONFORMANCE.md 4.2.16):
      *>   NOALIGN  B1 bits 0-3; B2 shares the byte by rule 1 -> bits 4-7; extent 8 bits  -> LENGTH 1
      *>   ALIGNED  B1 bits 0-3; B2 takes GR1's next byte      -> bits 8-11; extent 12 bits,
      *>            rule 4 pads to 16                                                    -> LENGTH 2
      *>   TABLE    T occurs 3, each occurrence byte-aligned by GR2: bits 0-3, 8-11, 16-19;
      *>            extent 20 bits, rule 4 pads to 24                                    -> LENGTH 3
      *>   NOTABLE  the same table without ALIGNED: 12 contiguous bits, padded to 16      -> LENGTH 2
      *> The stored values re-read per occurrence prove the OFFSET walk agrees with the EXTENT walk - the two
      *> used to spell 8.5.1.6.3's placement rule separately, which is how an ALIGNED table could have been
      *> sized right and addressed wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB487AL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NOALIGN.
          05 N1 PIC 1(4) USAGE BIT.
          05 N2 PIC 1(4) USAGE BIT.
       01 ALIGNGRP.
          05 B1 PIC 1(4) USAGE BIT.
          05 B2 PIC 1(4) USAGE BIT ALIGNED.
       01 TBLALIGN.
          05 T PIC 1(4) USAGE BIT OCCURS 3 ALIGNED.
       01 TBLPLAIN.
          05 U PIC 1(4) USAGE BIT OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NOALIGN=" FUNCTION LENGTH(NOALIGN)
           DISPLAY "ALIGNED=" FUNCTION LENGTH(ALIGNGRP)
           DISPLAY "TABLE=" FUNCTION LENGTH(TBLALIGN)
           DISPLAY "NOTABLE=" FUNCTION LENGTH(TBLPLAIN)
           MOVE B"1100" TO B1
           MOVE B"0011" TO B2
           DISPLAY "B1=" B1 " B2=" B2
           MOVE B"1000" TO T(1)
           MOVE B"0100" TO T(2)
           MOVE B"0010" TO T(3)
           DISPLAY "T=" T(1) "/" T(2) "/" T(3)
           GOBACK.
END PROGRAM PB487AL.
*>--- test
*> id: pb3564_aligned_filler_keeps_group_bits
*> rules: [GR-13.18.1.4-1, GR-13.18.1.4-2, GR-13.18.29.4-1, GR-14.9.25.4-4]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3564 - THE IMPLICIT FILLER AN ALIGNED CLAUSE GENERATES IS STORAGE OF ITS GROUP.
      *> ISO 13.18.1.4 GR1: ALIGNED "causes the subject of the entry to be aligned on the first bit of the first
      *> available byte boundary.  Implicit filler bits may be generated to complete the assignment of bits as
      *> described in 8.5.1.6.3."  GR2: "An ALIGNED clause specified for a multiple-occurrence data item applies to
      *> each occurrence of that item", so every occurrence of an ALIGNED table starts a byte and the bits between
      *> the occurrences are filler.  8.5.1.6.3: those filler bit positions "are implicitly described as a filler
      *> elementary bit data item", so a group move writes them and the group reads them back (14.9.25.4 GR4: a
      *> group move is an alphanumeric move, the bytes round-trip).
      *> ISO 13.18.29.4 GR1b: a bit group "is treated as though it were an elementary data item of usage bit and class
      *> and category boolean described with PICTURE 1(m), where m is the bit length of the group" - its filler bits are
      *> part of m, so a MOVE of m boolean positions to the bit group stores all of them, and DISPLAY shows all of them.
      *> 13.18.63.4 GR5: a VALUE on a group initializes "the group area ... without consideration for the individual
      *> elementary or group items contained within this group", so the filler positions take their share of the value.
      *>
      *> HOW EACH LEG CAN FAIL.  A filler without storage reads zero where the move put a one: L1 loses the pad and
      *> the tail of the ALIGNED table, L4 and L5 lose the six filler positions of the bit group, L6 loses them in the
      *> bytes the alias reads, and L3 proves an elementary store to a member leaves the filler next to it alone.
      *>
      *> DERIVATIONS (high-order bit first; ORD of a byte is its value + 1):
      *>   G   T PIC 1(3) ALIGNED OCCURS 2: T(1) = bits 0-2, filler bits 3-7; T(2) = bits 8-10, filler bits 11-15 (the bits
      *>       that reach the byte X starts on, 8.5.1.6.3); X = byte 3.   X"4F6E43": 0x4F = 0100 1111 -> T(1) = 010, pad 01111;
      *>       0x6E = 0110 1110 -> T(2) = 011, tail 01110; "C".   ORD: 80, 111, 68.
      *>   L3  MOVE B"101" TO T(1): 101 + pad 01111 = 0xAF -> ORD 176 (the pad is kept); MOVE B"000" TO T(2):
      *>       000 + tail 01110 = 0x0E -> ORD 15.
      *>   BG  GROUP-USAGE BIT, BA PIC 1(2), BB PIC 1(2) ALIGNED: BA = bits 0-1, filler bits 2-7, BB = bits 8-9, m = 10.
      *>       B"1011010110" = BA 10, filler 110101, BB 10.
      *>   BV  VALUE B"1111111111" over the same shape: every position of the area, filler included, is 1.
      *>   BG2/BW  the same group with a REDEFINES alias reading its bytes: 10110101 = 0xB5 -> ORD 182; the last two
      *>       positions 10 are bits 8-9 of the second byte: 10 000000 = 0x80 -> ORD 129.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3564AL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC 1(3) USAGE BIT ALIGNED OCCURS 2.
          05 X PIC X.
       01 G2 PIC X(3).
       01 BG GROUP-USAGE BIT.
          05 BA PIC 1(2).
          05 BB PIC 1(2) ALIGNED.
       01 BV GROUP-USAGE BIT VALUE B"1111111111".
          05 VA PIC 1(2).
          05 VB PIC 1(2) ALIGNED.
       01 BG2 GROUP-USAGE BIT.
          05 CA PIC 1(2).
          05 CB PIC 1(2) ALIGNED.
       01 BW REDEFINES BG2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE X"4F6E43" TO G
           DISPLAY "L1 T=" T(1) "/" T(2) " X=[" X "] ORD=" FUNCTION ORD(G(1:1)) ","
               FUNCTION ORD(G(2:1)) "," FUNCTION ORD(G(3:1))
           MOVE G TO G2
           DISPLAY "L2 G2=" FUNCTION ORD(G2(1:1)) "," FUNCTION ORD(G2(2:1)) "," FUNCTION ORD(G2(3:1))
           MOVE B"101" TO T(1)
           DISPLAY "L3 ORD=" FUNCTION ORD(G(1:1)) "," FUNCTION ORD(G(2:1))
           MOVE B"000" TO T(2)
           DISPLAY "L3 ORD=" FUNCTION ORD(G(1:1)) "," FUNCTION ORD(G(2:1))
           MOVE B"1011010110" TO BG
           DISPLAY "L4 BG=[" BG "] BA=[" BA "] BB=[" BB "]"
           DISPLAY "L5 BV=[" BV "] VA=[" VA "] VB=[" VB "]"
           MOVE B"1011010110" TO BG2
           DISPLAY "L6 BG2=[" BG2 "] CA=[" CA "] CB=[" CB "] BW=" FUNCTION ORD(BW(1:1)) ","
               FUNCTION ORD(BW(2:1))
           GOBACK.
END PROGRAM PB3564AL.
*>--- test
*> id: pb3564_aligned_table_of_one_occurrence
*> rules: [GR-13.18.1.4-1, GR-13.18.1.4-2, GR-13.18.29.4-1, GR-14.9.25.4-4]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3564 (review round 1, R1-1) - AN ALIGNED TABLE OF ONE OCCURRENCE HAS NO PAD BETWEEN OCCURRENCES.
      *> ISO 13.18.1.4 GR2: "An ALIGNED clause specified for a multiple-occurrence data item applies to each occurrence of
      *> that item", so the occurrences of an ALIGNED table sit one byte-aligned stride apart and the bits between them are
      *> filler (8.5.1.6.3: "implicitly described as a filler elementary bit data item").  A table that is declared OCCURS 1
      *> has one occurrence and therefore no bits between occurrences: the only filler it owns is the one that completes
      *> its last byte before the next item (the bits that precede the next item's natural boundary), exactly as for the
      *> same item written without OCCURS.  The compiler once stored the between-occurrence pad for every ALIGNED table
      *> and asked for it again for a one-occurrence table that has none, so the program below stopped the compiler.
      *> ISO 13.18.29.4 GR1b: a bit group "is treated as though it were an elementary data item of usage bit and class
      *> and category boolean described with PICTURE 1(m), where m is the bit length of the group"; ISO 14.9.25.4 GR4
      *> makes a group move an alphanumeric move, so the bytes a group receives are the bytes it holds.
      *>
      *> HOW EACH LEG CAN FAIL.  The compile itself (the program must translate and run); L1 reads the filler next to T1(1)
      *> from the group move (a filler that lost its storage reads 0100 0000 = '@' where the move wrote 0100 0001 = 'A');
      *> L3 reads the six filler bits and the seven gap bits of a bit group whose first member is a one-occurrence table.
      *>
      *> DERIVATIONS (high-order bit first; ORD of a byte is its value + 1):
      *>   A1  T1 PIC 1(3) ALIGNED OCCURS 1 is bits 0-2 of byte 1 and five filler bits follow; X1 is byte 2.  X"4F42":
      *>       0x4F = 0100 1111 -> T1(1) = 010, filler 01111; X1 = "B".  ORD(0x4F) = 80.
      *>   L2  MOVE B"101" TO T1(1) stores the three bits and keeps the filler: 101 01111 = 0xAF -> ORD 176.
      *>   L3  BG GROUP-USAGE BIT: S(1) holds SA PIC 1 (bit 0), seven filler bits, TA PIC 1(5) ALIGNED (bits 8-12), so
      *>       S is 13 bits wide; Z PIC 1(2) follows at bit 13 (a bit group's next member continues the bit position), so
      *>       BG is 15 bits.  MOVE ALL B"1" TO BG sets every one of the 15 positions, the seven gap bits included.
      *>   L4  INITIALIZE A1 WITH FILLER (14.9.20.4 5) a) 2.: the implicit filler is a receiving operand when the FILLER
      *>       phrase is specified) zeroes T1(1), the filler and sets X1 to a space: 0x00 -> ORD 1, space -> ORD 33.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3564O1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1.
          05 T1 PIC 1(3) USAGE BIT ALIGNED OCCURS 1.
          05 X1 PIC X.
       01 BG GROUP-USAGE BIT.
          05 S OCCURS 1.
             10 SA PIC 1.
             10 TA PIC 1(5) ALIGNED.
          05 Z PIC 1(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE X"4F42" TO A1
           DISPLAY "L1 T1=" T1(1) " X1=[" X1 "] ORD=" FUNCTION ORD(A1(1:1)) "," FUNCTION ORD(A1(2:1))
           MOVE B"101" TO T1(1)
           DISPLAY "L2 ORD=" FUNCTION ORD(A1(1:1))
           MOVE ALL B"1" TO BG
           DISPLAY "L3 SA=" SA(1) " TA=" TA(1) " Z=" Z " BG=[" BG "]"
           INITIALIZE A1 WITH FILLER
           DISPLAY "L4 ORD=" FUNCTION ORD(A1(1:1)) "," FUNCTION ORD(A1(2:1))
           GOBACK.
END PROGRAM PB3564O1.
*>--- test
*> id: pb1569_type_subject_level1_bit_alignment
*> rules: [GR-13.18.1.4-1, GR-13.18.57.4-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1569 — a group TYPE subject is aligned as a LEVEL 1 item, so a bit group typed after a
      *> same-level bit item starts on a fresh byte instead of sharing its predecessor's.
      *> ISO §2023:13.18.57.4 GR2d: "the subject of the entry is aligned as though it were a level 1 item"
      *>   (cite.py --check 13.18.57.4 -> OK §2023:13.18.57.4 GR2d).
      *> ISO §2023:8.5.1.6.3: "a bit group item immediately following a bit group item or elementary bit data
      *>   item of the same level" goes at the next bit position, but "Alignment of elementary bit data
      *>   items of level 1 or level 77 and a level 1 bit group are at the first bit of a byte"
      *>   (cite.py --check 8.5.1.6.3 -> OK, both).
      *> ISO §2023:13.18.49.4 GR1: SAME AS acts "as though the data description identified by data-name-1 had
      *>   been coded in place of the SAME AS clause" (cite.py --check 13.18.49.4 -> OK §2023:13.18.49.4 GR1) —
      *>   so a SAME AS of a TYPE subject re-states its TYPE clause and inherits GR2 d), while a SAME AS of
      *>   a plain level-1 bit group does NOT: its level-number is excluded, and §2023:13.18.49.4 has no d).
      *> DERIVATION (bits high-order first; every record is cleared to all-zero bits first):
      *>  R  = F(1) | filler(7) | S{B1 B2}(2) T(1) | filler(5)  -> 16 bits, BYTE-LENGTH 02
      *>       T is an elementary bit item after the same-level bit group S: next bit (rule 1)
      *>       F=1 B1=1 B2=1 T=1  -> RV=1000000011100000
      *>  E  = EF(1) ES(1) | filler(6): ES's type BE is ELEMENTARY — no GR2, so it
      *>       shares EF's byte (rule 1)        -> BYTE-LENGTH 01, EV=11000000
      *>  K  = KA(8)      | KB(2) | filler(6): byte-aligned control   -> BYTE-LENGTH 02
      *>  R2 = F2(1) | filler(7) | S2{B1 B2}(2) | filler(6): S2 SAME AS the TYPE subject A
      *>                                          -> BYTE-LENGTH 02, R2V=1000000011000000
      *>  R3 = F3(1) S3{P1 P2}(2) | filler(5): S3 SAME AS the plain level-1 bit group PB
      *>       continues F3's byte (rule 2)     -> BYTE-LENGTH 01, S3=11
      *>  Z  = TYPE TT, whose member H is itself a TYPE BT subject after the same-level bit G:
      *>       the reproduced member keeps d) (§2023:13.18.58.4 GR3 — "subordinate data descriptions are
      *>       assumed by data defined using the type-name", cite.py --check -> OK) -> BYTE-LENGTH 02
      *>  AL = AF(1) | filler(7) | AG(1) | filler(7): the SIBLING ARM — an ALIGNED member (§2023:13.18.1.4
      *>       GR1 "aligned on the first bit of the first available byte boundary", cite.py --check
      *>       13.18.1.4 -> OK §2023:13.18.1.4 GR1) likewise starts a fresh byte, and a group MOVE composes and
      *>       distributes the record image by that same placement in both directions:
      *>       AL -> AX puts AF at bit 1 and AG at bit 9        -> AX19=11
      *>       AX (bit 9 set only) -> AL sets AG, clears AF    -> AFG=01
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1569TA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BT TYPEDEF GROUP-USAGE BIT.
           05  B1          PIC 1 USAGE BIT.
           05  B2          PIC 1 USAGE BIT.
       01  BE TYPEDEF      PIC 1 USAGE BIT.
       01  R.
           05  F           PIC 1 USAGE BIT.
           05  S TYPE BT.
           05  T           PIC 1 USAGE BIT.
       01  RV REDEFINES R  PIC 1(16) USAGE BIT.
       01  E.
           05  EF          PIC 1 USAGE BIT.
           05  ES TYPE BE.
       01  EV REDEFINES E  PIC 1(8) USAGE BIT.
       01  K.
           05  KA          PIC X.
           05  KB TYPE BT.
       01  A TYPE BT.
       01  PB GROUP-USAGE BIT.
           05  P1          PIC 1 USAGE BIT.
           05  P2          PIC 1 USAGE BIT.
       01  R2.
           05  F2          PIC 1 USAGE BIT.
           05  S2 SAME AS A.
       01  R2V REDEFINES R2 PIC 1(16) USAGE BIT.
       01  R3.
           05  F3          PIC 1 USAGE BIT.
           05  S3 SAME AS PB.
       01  TT TYPEDEF.
           05  G           PIC 1 USAGE BIT.
           05  H TYPE BT.
       01  Z TYPE TT.
       01  AL.
           05  AF          PIC 1 USAGE BIT.
           05  AG          PIC 1 USAGE BIT ALIGNED.
       01  AX.
           05  AXV         PIC 1(16) USAGE BIT.
       01  N               PIC 99.
       PROCEDURE DIVISION.
           MOVE B"0000000000000000" TO RV.
           MOVE B"1" TO F.
           MOVE B"1" TO B1 OF S.
           MOVE B"1" TO B2 OF S.
           MOVE B"1" TO T.
           MOVE FUNCTION BYTE-LENGTH (R) TO N.
           DISPLAY "BLR=" N.
           DISPLAY "RV=" RV.
           MOVE B"00000000" TO EV.
           MOVE B"1" TO EF.
           MOVE B"1" TO ES.
           MOVE FUNCTION BYTE-LENGTH (E) TO N.
           DISPLAY "BLE=" N.
           DISPLAY "EV=" EV.
           MOVE FUNCTION BYTE-LENGTH (K) TO N.
           DISPLAY "BLK=" N.
           MOVE B"0000000000000000" TO R2V.
           MOVE B"1" TO F2.
           MOVE B"1" TO B1 OF S2.
           MOVE B"1" TO B2 OF S2.
           MOVE FUNCTION BYTE-LENGTH (R2) TO N.
           DISPLAY "BLR2=" N.
           DISPLAY "R2V=" R2V.
           MOVE B"1" TO F3.
           MOVE B"1" TO P1 OF S3.
           MOVE B"1" TO P2 OF S3.
           MOVE FUNCTION BYTE-LENGTH (R3) TO N.
           DISPLAY "BLR3=" N.
           DISPLAY "S3=" S3.
           MOVE FUNCTION BYTE-LENGTH (Z) TO N.
           DISPLAY "BLZ=" N.
           MOVE B"1" TO AF.
           MOVE B"1" TO AG.
           MOVE AL TO AX.
           DISPLAY "AX19=" AXV (1:1) AXV (9:1).
           MOVE B"0000000010000000" TO AXV.
           MOVE AX TO AL.
           DISPLAY "AFG=" AF AG.
           GOBACK.
END PROGRAM PB1569TA.
*>--- test
*> id: pb1654-aligned-numeric-edited
*> rules: [SR-13.18.1.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1654 - ISO 13.18.1.3 syntax rule 1: "The ALIGNED clause may be specified only for a bit group
      *> item or an elementary bit data item."  The refusal is COBOL1942 either way; what this test pins is the
      *> WORDS of its subject description, which must name what the entry IS (an elementary item of category numeric-edited (8.5.2.1 Table 2), not the enum name 'numericedited').
      *> NOT rejected at 85: ISO 8.9 reserves ALIGNED only from 2002 (see pb487-aligned-non-bit-subject).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1654NED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC ZZ9 ALIGNED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb1654-aligned-object-reference
*> rules: [SR-13.18.1.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1654 - ISO 13.18.1.3 syntax rule 1: "The ALIGNED clause may be specified only for a bit group
      *> item or an elementary bit data item."  The refusal is COBOL1942 either way; what this test pins is the
      *> WORDS of its subject description, which must name what the entry IS (an elementary item of category object-reference (8.5.2.1 Table 2), not the enum name 'objectreference').
      *> NOT rejected at 85: ISO 8.9 reserves ALIGNED only from 2002 (see pb487-aligned-non-bit-subject).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1654ORF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N USAGE OBJECT REFERENCE ALIGNED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb1654-aligned-strong-typedef
*> rules: [SR-13.18.1.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1654 - ISO 13.18.1.3 syntax rule 1: "The ALIGNED clause may be specified only for a bit group
      *> item or an elementary bit data item."  The refusal is COBOL1942 either way; what this test pins is the
      *> WORDS of its subject description, which must name what the entry IS (a group of a STRONG type declaration, which no GROUP-USAGE BIT clause can make a bit group (13.18.29.3 SR1; 8.5.3.1)).
      *> NOT rejected at 85: ISO 8.9 reserves ALIGNED only from 2002 (see pb487-aligned-non-bit-subject).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1654STR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG ALIGNED.
          05 A PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb1654-aligned-variable-length-group
*> rules: [SR-13.18.1.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1654 - ISO 13.18.1.3 syntax rule 1: "The ALIGNED clause may be specified only for a bit group
      *> item or an elementary bit data item."  The refusal is COBOL1942 either way; what this test pins is the
      *> WORDS of its subject description, which must name what the entry IS (a variable-length group, which 13.18.29.4 GR3 excludes from the alphanumeric group items (8.5.1.12.1)).
      *> NOT rejected at 85: ISO 8.9 reserves ALIGNED only from 2002 (see pb487-aligned-non-bit-subject).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1654VAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G ALIGNED.
          05 A PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb4603-aligned-national-boolean
*> rules: [SR-13.18.1.3-1]
*> portable: unverified
*>---
      *> kb/Work PB4603 - ISO 13.18.1.3 syntax rule 1: "The ALIGNED clause may be specified only for a bit group
      *> item or an elementary bit data item."  An elementary bit data item is one described with USAGE BIT
      *> (13.18.60.4 general rule 5).  B is a boolean item (PICTURE 1(4)) described with USAGE NATIONAL, which
      *> 13.18.60.3 syntax rule 12 permits: "An elementary data item with usage national shall be described with a
      *> picture character-string that describes a boolean, national, national-edited, numeric, or
      *> numeric-edited data item."  So the entry is refused (COBOL1942), and what this test pins is the WORDS of its
      *> subject description: it names the item's category (a category-boolean item, 8.5.2.1 Table 2) and must not
      *> say its usage is DISPLAY, which is untrue of this entry.
      *> NOT rejected at 85: ISO 8.9 reserves ALIGNED only from 2002 (see pb487-aligned-non-bit-subject).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4603NBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(4) USAGE NATIONAL ALIGNED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb487-aligned-non-bit-subject
*> rules: [SR-13.18.1.3-1, FMT-13.18.1.2]
*> portable: unverified
*>---
      *> kb/Work PB487 - ISO 13.18.1.3 syntax rule 1: "The ALIGNED clause may be specified only for a bit group
      *> item or an elementary bit data item."  A is an ALPHANUMERIC group item (no GROUP-USAGE BIT clause, and
      *> none inherited), so the clause has no defined subject here: 13.18.1.4 GR1 states its whole effect in
      *> BITS ("aligned on the first bit of the first available byte boundary", with implicit filler bits per
      *> 8.5.1.6.3), which is meaningless for a byte-aligned alphanumeric group.  Accepting it inert is the
      *> silent-wrong-layout outcome that rule exists to prevent, so it is refused: COBOL1942.
      *> NOT rejected at 85: ISO 8.9 reserves ALIGNED only from 2002, so at COBOL-85 the word is a
      *> user-defined word and this source is a different program - the 2002 introduction gate (COBOL0900,
      *> constructs.json row aligned-clause-2002) is what answers there, and the edition-matrix row owns it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB487SR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A ALIGNED.
          05 B PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
