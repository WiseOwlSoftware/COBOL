*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3564_initialize_with_filler_in_shared_storage
*> rules: [GR-14.9.20.4-5, GR-14.9.20.4-6]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3564 (review round 2, R2-1) - INITIALIZE ... WITH FILLER RESETS THE IMPLICIT FILLER BITS OF A GROUP THAT
      *> LIVES IN SHARED STORAGE: an EXTERNAL record, a BASED record and a REDEFINES area.  The record-struct lane
      *> (cases/14.9.20-INITIALIZE/pb3564_initialize_with_filler_resets_implicit_filler) holds the filler in a field of its
      *> own; here the group's bits, filler included, are bytes of one shared backing (13.18.44.4 GR1: "Storage association
      *> for the subject of the entry starts at the first bit of the data item referenced by data-name-2"), so each gap of
      *> filler is addressed as the elementary bit item 8.5.1.6.3 says it is ("implicitly described as a filler elementary
      *> bit data item") at its own bit position of that backing.
      *> ISO 14.9.20.4 5) a) 2.: "If the FILLER phrase is not specified, elementary data items with an explicit or
      *> implicit FILLER clause" are not receiving operands, so a bare INITIALIZE leaves the filler and INITIALIZE ...
      *> WITH FILLER makes it a receiver: category boolean, so the default sender is ZEROES (GR6 c) and a REPLACING
      *> BOOLEAN DATA sender (GR6 b) is moved to EACH gap as to any other boolean item.
      *>
      *> HOW EACH LEG CAN FAIL.  Every value is read as a byte through FUNCTION ORD (byte + 1).  A filler that INITIALIZE
      *> WITH FILLER did not reach keeps its group-move value where the rule requires zero (the "with" legs of E1, E2, B3
      *> and R4, and E5), a filler that a bare INITIALIZE reset reads zero where the rule requires the group-move value
      *> (the "bare" legs of E1, E2, B3 and R4), and a compiler that cannot address the filler in these lanes aborts the
      *> run instead of printing.
      *>
      *> DERIVATIONS (high-order bit first; "A" = 0x41, "B" = 0x42, space = 0x20; a group MOVE of an alphanumeric literal
      *> writes the group's bytes as they are, 14.9.25.4 GR4, and pads with spaces):
      *>   E1  PIC 1(3) ALIGNED OCCURS 2 then PIC X: each occurrence sits at the start of a byte (13.18.1.4 GR2), so byte 1
      *>       = T(1) 3 bits + 5 filler bits, byte 2 = T(2) 3 bits + 5 tail bits, byte 3 = the character.  MOVE "AB":
      *>       0x41, 0x42, space.  Bare INITIALIZE zeroes T(1), T(2) and the character: 0x01, 0x02, space -> ORD 2,3,33.
      *>       WITH FILLER zeroes the five-bit gap between the occurrences and the five-bit tail too: ORD 1,1,33.
      *>   E2  PIC 1 then two PIC X: the bit is the first bit of byte 1 and seven filler bits complete the byte.  MOVE "AB":
      *>       byte 1 = 0x41.  Bare: bit zeroed, filler 1000001 kept: 0x41 -> ORD 66; both characters spaces: 33,33.
      *>       WITH FILLER: 0x00 -> ORD 1,33,33.
      *>   B3  the BASED twin of E1: ORD 2,3,33 bare, 1,1,33 with the filler.
      *>   R4  a REDEFINES area (a Tier-B class): B is a view of A (three characters) with the shape of E1; the same
      *>       bytes: ORD 2,3,33 bare, 1,1,33 with the filler.
      *>   E5  PIC 1(3) ALIGNED OCCURS 3 then PIC X, MOVE "ABCD" -> 0x41 0x42 0x43 "D".  INITIALIZE ... WITH FILLER
      *>       REPLACING BOOLEAN DATA BY B"1" sends B"1" to every boolean receiver: each T(i) takes 1 left-justified in
      *>       its three positions (100), and each gap (two between the occurrences, one tail) is its OWN five-position
      *>       boolean item that takes it too (10000): 100 10000 = 0x90 per byte -> ORD 145,145,145; the character is not
      *>       boolean and keeps "D" -> ORD 69.  The explicit PIC 1(3) / FILLER PIC 1(5) record H5 is the control and reads
      *>       the same.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3564SH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 EXTERNAL.
          05 E1-T PIC 1(3) USAGE BIT ALIGNED OCCURS 2.
          05 E1-X PIC X.
       01 E2 EXTERNAL.
          05 E2-B PIC 1 USAGE BIT.
          05 E2-X PIC X.
          05 E2-Y PIC X.
       01 B3 BASED.
          05 B3-T PIC 1(3) USAGE BIT ALIGNED OCCURS 2.
          05 B3-X PIC X.
       01 R4.
          05 R4-A PIC X(3).
          05 R4-B REDEFINES R4-A.
             10 R4-T PIC 1(3) USAGE BIT ALIGNED OCCURS 2.
             10 R4-X PIC X.
       01 E5 EXTERNAL.
          05 E5-T PIC 1(3) USAGE BIT ALIGNED OCCURS 3.
          05 E5-X PIC X.
       01 H5.
          05 H5-T1 PIC 1(3) USAGE BIT.
          05 FILLER PIC 1(5) USAGE BIT.
          05 H5-T2 PIC 1(3) USAGE BIT.
          05 FILLER PIC 1(5) USAGE BIT.
          05 H5-T3 PIC 1(3) USAGE BIT.
          05 FILLER PIC 1(5) USAGE BIT.
          05 H5-X PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO E1
           INITIALIZE E1
           DISPLAY "E1 bare " FUNCTION ORD(E1(1:1)) "," FUNCTION ORD(E1(2:1)) "," FUNCTION ORD(E1(3:1))
           MOVE "AB" TO E1
           INITIALIZE E1 WITH FILLER
           DISPLAY "E1 with " FUNCTION ORD(E1(1:1)) "," FUNCTION ORD(E1(2:1)) "," FUNCTION ORD(E1(3:1))
           MOVE "AB" TO E2
           INITIALIZE E2
           DISPLAY "E2 bare " FUNCTION ORD(E2(1:1)) "," FUNCTION ORD(E2(2:1)) "," FUNCTION ORD(E2(3:1))
           MOVE "AB" TO E2
           INITIALIZE E2 WITH FILLER
           DISPLAY "E2 with " FUNCTION ORD(E2(1:1)) "," FUNCTION ORD(E2(2:1)) "," FUNCTION ORD(E2(3:1))
           ALLOCATE B3
           MOVE "AB" TO B3
           INITIALIZE B3
           DISPLAY "B3 bare " FUNCTION ORD(B3(1:1)) "," FUNCTION ORD(B3(2:1)) "," FUNCTION ORD(B3(3:1))
           MOVE "AB" TO B3
           INITIALIZE B3 WITH FILLER
           DISPLAY "B3 with " FUNCTION ORD(B3(1:1)) "," FUNCTION ORD(B3(2:1)) "," FUNCTION ORD(B3(3:1))
           MOVE "AB" TO R4
           INITIALIZE R4-B
           DISPLAY "R4 bare " FUNCTION ORD(R4(1:1)) "," FUNCTION ORD(R4(2:1)) "," FUNCTION ORD(R4(3:1))
           MOVE "AB" TO R4
           INITIALIZE R4-B WITH FILLER
           DISPLAY "R4 with " FUNCTION ORD(R4(1:1)) "," FUNCTION ORD(R4(2:1)) "," FUNCTION ORD(R4(3:1))
           MOVE "ABCD" TO E5
           MOVE X"FFFFFF44" TO H5
           INITIALIZE E5 WITH FILLER REPLACING BOOLEAN DATA BY B"1"
           INITIALIZE H5 WITH FILLER REPLACING BOOLEAN DATA BY B"1"
           DISPLAY "E5 " FUNCTION ORD(E5(1:1)) "," FUNCTION ORD(E5(2:1)) "," FUNCTION ORD(E5(3:1)) "," FUNCTION ORD(E5(4:1))
               " H5 " FUNCTION ORD(H5(1:1)) "," FUNCTION ORD(H5(2:1)) "," FUNCTION ORD(H5(3:1)) "," FUNCTION ORD(H5(4:1))
           GOBACK.
END PROGRAM PB3564SH.
*>--- test
*> id: pb3564_initialize_with_filler_resets_implicit_filler
*> rules: [GR-14.9.20.4-5, GR-14.9.20.4-6]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3564 (review round 1, R1-4) - INITIALIZE ... WITH FILLER RESETS THE IMPLICIT FILLER BITS.
      *> ISO 8.5.1.6.3 (Alignment of data items of usage bit): the bit positions skipped to reach the next item's natural
      *> boundary, and those that complete the last byte of a record, "are implicitly described as a filler elementary
      *> bit data item".  Such an item is data of its group (a group MOVE writes it, see the MOVE golden
      *> cases/14.9.25-MOVE/pb3564_group_move_keeps_bit_filler).
      *> ISO 14.9.20.4 5) a) 2.: "If the FILLER phrase is not specified, elementary data items with an explicit or
      *> implicit FILLER clause" are not receiving operands, so a bare INITIALIZE leaves the implicit filler bits and
      *> INITIALIZE ... WITH FILLER makes them receivers: category boolean, so the default sender is ZEROES (GR6 c) and
      *> a REPLACING BOOLEAN DATA sender (GR6 b) is moved to them like to any other boolean item.
      *>
      *> HOW EACH LEG CAN FAIL.  Every value is read as a byte through FUNCTION ORD (byte + 1), so a filler that INITIALIZE
      *> WITH FILLER did not reach keeps its group-move value where the rule requires zero (L2, L3, L4, L5, L6) and a filler
      *> that a bare INITIALIZE reset reads zero where the rule requires the group-move value (L1, L4, L5).
      *>
      *> DERIVATIONS (high-order bit first; ORD of a byte is its value + 1; "A" = 0x41, "B" = 0x42, space = 0x20):
      *>   L1  G1 = "AB": G1-B is the first bit of 0x41 = 0100 0001, so G1-B = 0 and the seven filler bits are 1000001.
      *>       INITIALIZE G1 stores 0 in G1-B and a space in G1-X and leaves the filler: 0 1000001 = 0x41 -> ORD 66; the
      *>       space is ORD 33.
      *>   L2  INITIALIZE G1 WITH FILLER also zeroes the seven filler bits: 0x00 -> ORD 1; space -> 33.
      *>   L3  G2 is a table of two (bit, character) elements, MOVE "ABCD": every element's filler is the seven low bits of
      *>       its first byte; WITH FILLER zeroes them in both elements: ORD 1, 33, 1, 33.
      *>   L4  G4's table T is PIC 1(3) ALIGNED OCCURS 3, so each occurrence sits at the start of a byte and five filler
      *>       bits follow it (13.18.1.4 GR2).  MOVE "ABCD" stores 0x41 0x42 0x43 0x44 (T(3) = 010 with filler 00011, G4-X =
      *>       "D").  A bare INITIALIZE zeroes the three bits of each T occurrence only: 0000 0001, 0000 0010, 0000 0011 ->
      *>       ORD 2, 3, 4; G4-X is a space, ORD 33.  WITH FILLER zeroes the five filler bits as well: ORD 1, 1, 1, 33.
      *>   L5  G5 is a bit group, B1 PIC 1(2) then B2 PIC 1(3) ALIGNED: B1 is bits 1-2, six filler bits advance to the byte
      *>       boundary, B2 is bits 9-11 (11 bits).  MOVE ALL B"1" sets all eleven.  A bare INITIALIZE zeroes B1 and B2 and
      *>       leaves the gap: 00 111111 000.  WITH FILLER zeroes the gap too: 00000000000.
      *>   L6  INITIALIZE ... WITH FILLER REPLACING BOOLEAN DATA BY B"1" sends B"1" to every boolean receiver: G6-B takes
      *>       1, and the seven implicit filler bits are a boolean item of seven positions, which takes B"1" as a MOVE of
      *>       B"1" to PIC 1(7) does (the explicit FILLER PIC 1(7) of H6 is the control, and both read the same):
      *>       1 1000000 = 0xC0 -> ORD 193; the character is not boolean, so it keeps its value "B" = ORD 67.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3564IF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 G1-B PIC 1 USAGE BIT.
          05 G1-X PIC X.
       01 G2.
          05 G2-E OCCURS 2.
             10 G2-B PIC 1 USAGE BIT.
             10 G2-X PIC X.
       01 G4.
          05 G4-T PIC 1(3) USAGE BIT ALIGNED OCCURS 3.
          05 G4-X PIC X.
       01 G5 GROUP-USAGE BIT.
          05 G5-B1 PIC 1(2).
          05 G5-B2 PIC 1(3) ALIGNED.
       01 G6.
          05 G6-B PIC 1 USAGE BIT.
          05 G6-X PIC X.
       01 H6.
          05 H6-B PIC 1 USAGE BIT.
          05 FILLER PIC 1(7) USAGE BIT.
          05 H6-X PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO G1
           INITIALIZE G1
           DISPLAY "L1 " FUNCTION ORD(G1(1:1)) "," FUNCTION ORD(G1(2:1))
           MOVE "AB" TO G1
           INITIALIZE G1 WITH FILLER
           DISPLAY "L2 " FUNCTION ORD(G1(1:1)) "," FUNCTION ORD(G1(2:1))
           MOVE "ABCD" TO G2
           INITIALIZE G2 WITH FILLER
           DISPLAY "L3 " FUNCTION ORD(G2(1:1)) "," FUNCTION ORD(G2(2:1)) ","
               FUNCTION ORD(G2(3:1)) "," FUNCTION ORD(G2(4:1))
           MOVE "ABCD" TO G4
           INITIALIZE G4
           DISPLAY "L4 bare " FUNCTION ORD(G4(1:1)) "," FUNCTION ORD(G4(2:1)) ","
               FUNCTION ORD(G4(3:1)) "," FUNCTION ORD(G4(4:1))
           MOVE "ABCD" TO G4
           INITIALIZE G4 WITH FILLER
           DISPLAY "L4 with " FUNCTION ORD(G4(1:1)) "," FUNCTION ORD(G4(2:1)) ","
               FUNCTION ORD(G4(3:1)) "," FUNCTION ORD(G4(4:1))
           MOVE ALL B"1" TO G5
           INITIALIZE G5
           DISPLAY "L5 bare " G5
           MOVE ALL B"1" TO G5
           INITIALIZE G5 WITH FILLER
           DISPLAY "L5 with " G5
           MOVE "AB" TO G6
           MOVE X"FF42" TO H6
           INITIALIZE G6 WITH FILLER REPLACING BOOLEAN DATA BY B"1"
           INITIALIZE H6 WITH FILLER REPLACING BOOLEAN DATA BY B"1"
           DISPLAY "L6 G6 " FUNCTION ORD(G6(1:1)) "," FUNCTION ORD(G6(2:1))
               " H6 " FUNCTION ORD(H6(1:1)) "," FUNCTION ORD(H6(2:1))
           GOBACK.
END PROGRAM PB3564IF.
*>--- test
*> id: pb3597_initialize_with_filler_replacing_boolean_in_a_table_pad
*> rules: [GR-14.9.20.4-5, GR-14.9.20.4-6]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3597 - INITIALIZE ... WITH FILLER ... REPLACING BOOLEAN DATA RECEIVES EACH GAP BETWEEN THE OCCURRENCES OF AN
      *> ALIGNED BIT TABLE AS THE ELEMENTARY ITEM IT IS, in an ordinary (record) group.  ISO 8.5.1.6.3: the bit positions
      *> generated "as needed to advance alignment to a required natural boundary for the next item within that group"
      *> are "implicitly described as a filler elementary bit data item", so a table of n occurrences has n - 1 filler
      *> items between its occurrences (13.18.1.4 GR2: ALIGNED "applies to each occurrence of that item") and one more
      *> after the last when a byte must be completed.  ISO 14.9.20.4 5) a) 2.: "If the FILLER phrase is not specified,
      *> elementary data items with an explicit or implicit FILLER clause" are not receiving operands, so WITH FILLER makes
      *> every one a receiver, and a REPLACING BOOLEAN DATA sender is moved to EACH of them as to any other boolean item.
      *> The compiler stored the gaps of such a table as ONE string and refused this statement at run time by name; the
      *> sender has to reach each gap on its own (B"1" is one position, a gap is five: B"1" moved to ONE string of ten
      *> positions would set the first gap's first position and leave the second gap zero).
      *>
      *> HOW EACH LEG CAN FAIL.  Every value is read as a byte through FUNCTION ORD (byte + 1).  A compiler that refuses the
      *> statement aborts the run instead of printing; one that smears the sender across the stored pad prints 145 for the
      *> first byte and 1 or 129 for the second; one that leaves the gaps alone prints 129 for every byte; the explicit
      *> PIC 1(3) / FILLER PIC 1(5) record H is the control and reads the same as the table.
      *>
      *> DERIVATION (high-order bit first; "A" = 0x41, "B" = 0x42, "C" = 0x43, "D" = 0x44; a group MOVE of an alphanumeric
      *> literal writes the group's bytes as they are, 14.9.25.4 GR4):
      *>   T PIC 1(3) ALIGNED OCCURS 3 then PIC X: each occurrence starts a byte, so byte 1 = T(1) + 5 filler bits, byte 2 =
      *>   T(2) + 5 filler bits, byte 3 = T(3) + 5 tail bits, byte 4 = the character.  MOVE "ABCD" -> 0x41 0x42 0x43 "D".
      *>   REPLACING ALPHANUMERIC DATA BY "Z" reaches the character only: ORD 66,67,68,91 (the boolean bits are untouched).
      *>   REPLACING BOOLEAN DATA BY B"1" sends B"1" to every boolean receiver: each T(i) takes 1 left-justified in its
      *>   three positions (100) and each of the two gaps and the tail is its OWN five-position boolean item that takes it
      *>   too (10000): 100 10000 = 0x90 per byte -> ORD 145,145,145; the character is not boolean and keeps "Z" -> ORD 91.
      *>   WITH ZEROES default (no REPLACING): every gap and the tail become zero -> bytes 0x00 -> ORD 1,1,1; the
      *>   character is spaces by the default -> ORD 33.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3597PAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 G-T PIC 1(3) USAGE BIT ALIGNED OCCURS 3.
          05 G-X PIC X.
       01 H.
          05 H-T1 PIC 1(3) USAGE BIT.
          05 FILLER PIC 1(5) USAGE BIT.
          05 H-T2 PIC 1(3) USAGE BIT.
          05 FILLER PIC 1(5) USAGE BIT.
          05 H-T3 PIC 1(3) USAGE BIT.
          05 FILLER PIC 1(5) USAGE BIT.
          05 H-X PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCD" TO G
           INITIALIZE G WITH FILLER REPLACING ALPHANUMERIC DATA BY "Z"
           DISPLAY "G alnum " FUNCTION ORD(G(1:1)) "," FUNCTION ORD(G(2:1)) "," FUNCTION ORD(G(3:1)) "," FUNCTION ORD(G(4:1))
           INITIALIZE G WITH FILLER REPLACING BOOLEAN DATA BY B"1"
           DISPLAY "G bool " FUNCTION ORD(G(1:1)) "," FUNCTION ORD(G(2:1)) "," FUNCTION ORD(G(3:1)) "," FUNCTION ORD(G(4:1))
           MOVE "ABCD" TO H
           INITIALIZE H WITH FILLER REPLACING ALPHANUMERIC DATA BY "Z"
           INITIALIZE H WITH FILLER REPLACING BOOLEAN DATA BY B"1"
           DISPLAY "H bool " FUNCTION ORD(H(1:1)) "," FUNCTION ORD(H(2:1)) "," FUNCTION ORD(H(3:1)) "," FUNCTION ORD(H(4:1))
           MOVE "ABCD" TO G
           INITIALIZE G WITH FILLER
           DISPLAY "G zero " FUNCTION ORD(G(1:1)) "," FUNCTION ORD(G(2:1)) "," FUNCTION ORD(G(3:1)) "," FUNCTION ORD(G(4:1))
           GOBACK.
END PROGRAM PB3597PAD.
*>--- test
*> id: pb418_initialize_table_value_arms
*> rules: [GR-14.9.20.4-5, GR-14.9.20.4-6]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB418TV.
      *> kb/Work PB418 — ISO 14.9.20.4 GR5c1c and GR6a3, the PER-OCCURRENCE arm of the VALUE phrase, at the
      *> introduction edition of the Format 2 (table) VALUE clause and of the TO VALUE / THEN TO DEFAULT phrases
      *> (COBOL-2002).
      *>
      *> GR5c1c: "A table format VALUE clause is specified in the data description entry of the elementary item
      *> and that VALUE clause specifies a value for the particular occurrence of the elementary data item."
      *> GR6a3: "Otherwise, the sending-operand is determined by the literal in the VALUE clause specified in the
      *> data description entry of the data item. If the data item is a table element, the literal in the VALUE
      *> clause that corresponds to the occurrence being initialized determines the sending-operand."
      *> GR6b: "If the data item does not qualify as a receiving-operand because of the VALUE phrase, but does
      *> qualify because of the REPLACING phrase, the sending-operand is the literal-1 or identifier-2 associated
      *> with the category specified in the REPLACING phrase."
      *> GR6c: "If the data item does not qualify in accordance with General rules 6a and 6b" - the category fill
      *> table, Alphanumeric -> "Figurative constant alphanumeric SPACES", Numeric -> "Figurative constant ZEROES".
      *> GR5c3 "The DEFAULT phrase is specified"; GR5c4 "Neither the REPLACING phrase nor the VALUE phrase is
      *> specified".
      *>
      *> T1 gives occurrences 1 and 2 a value and says NOTHING about 3 and 4, so GR5c1c is true for exactly two
      *> of the four occurrences - which is what makes this table the witness for the whole of GR5c/GR6: one
      *> statement has to take two different arms for two occurrences of ONE elementary item.
      *>
      *> EXPECTED, DERIVED FROM THE RULES ABOVE AND WRITTEN DOWN BEFORE THE RUN:
      *>   0[AA|BB|  |  |42]    initial state - 13.18.63.4 does not define the content of an occurrence outside
      *>                        every FROM..TO range, so 3 and 4 take the VALUE-less alphanumeric default.
      *>   1[AA|BB|ZZ|ZZ|42]    ALL TO VALUE: occurrences 1-2 qualify by GR5c1c and GR6a3 restores AA / BB;
      *>                        occurrences 3-4 fail GR5c1 (no value for THAT occurrence), fail GR5c2 (no
      *>                        REPLACING) and GR5c3 (no DEFAULT), and fail GR5c4 (the VALUE phrase IS specified)
      *>                        - they are not receiving-operands and keep ZZ. N1 qualifies by GR5c1b -> 42.
      *>   2[AA|BB|  |  |42]    ALL TO VALUE THEN TO DEFAULT: 1-2 still qualify through the VALUE phrase, so GR6a
      *>                        - the FIRST arm of GR6 - still fixes their sender to AA / BB; 3-4 now qualify by
      *>                        GR5c3 and fall to GR6c's alphanumeric SPACES. N1 keeps its GR6a3 42.
      *>   3[XY|XY|XY|XY|07]    REPLACING ALPHANUMERIC alone: every occurrence qualifies by GR5c2 and takes the
      *>                        GR6b sender. N1 is category numeric, is not named, and GR5c4 is false because a
      *>                        REPLACING phrase IS specified - it keeps the 07 the program moved in.
      *>   4[AA|BB|XY|XY|42]    ALL TO VALUE REPLACING ALPHANUMERIC: GR6a beats GR6b where both qualify (1-2),
      *>                        and GR6b covers the occurrences GR5c1c does not key (3-4).
      *>   5[AA|BB|XY|XY|42]    ... THEN TO DEFAULT added: GR6b still beats GR6c, so 3-4 stay XY, not spaces.
      *>   6[123|456]           a TWO-dimensional table VALUE (13.18.63.3 SR20's subscript tuple, most inclusive
      *>                        first): GR5c1c and GR6a3 apply per OCCURRENCE TUPLE, not per element entry.
      *>   7[000|000]           CONTROL - the bare COBOL-85 form reaches the same elements through GR5c4 and
      *>                        GR6c's "Numeric | Figurative constant ZEROES" row.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
           05 T1 PIC X(2) OCCURS 4 VALUES ARE "AA" "BB" FROM (1) TO (2).
           05 N1 PIC 9(2) VALUE 42.
       01 G2.
           05 R2 OCCURS 2.
               10 M2 PIC 9 OCCURS 3 VALUES ARE 1 2 3 4 5 6 FROM (1 1) TO (2 3).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "0[" T1(1) "|" T1(2) "|" T1(3) "|" T1(4) "|" N1 "]"

           PERFORM SCRAMBLE-1
           INITIALIZE G1 ALL TO VALUE
           DISPLAY "1[" T1(1) "|" T1(2) "|" T1(3) "|" T1(4) "|" N1 "]"

           PERFORM SCRAMBLE-1
           INITIALIZE G1 ALL TO VALUE THEN TO DEFAULT
           DISPLAY "2[" T1(1) "|" T1(2) "|" T1(3) "|" T1(4) "|" N1 "]"

           PERFORM SCRAMBLE-1
           INITIALIZE G1 REPLACING ALPHANUMERIC DATA BY "XY"
           DISPLAY "3[" T1(1) "|" T1(2) "|" T1(3) "|" T1(4) "|" N1 "]"

           PERFORM SCRAMBLE-1
           INITIALIZE G1 ALL TO VALUE REPLACING ALPHANUMERIC DATA BY "XY"
           DISPLAY "4[" T1(1) "|" T1(2) "|" T1(3) "|" T1(4) "|" N1 "]"

           PERFORM SCRAMBLE-1
           INITIALIZE G1 ALL TO VALUE REPLACING ALPHANUMERIC DATA BY "XY"
               THEN TO DEFAULT
           DISPLAY "5[" T1(1) "|" T1(2) "|" T1(3) "|" T1(4) "|" N1 "]"

           PERFORM SCRAMBLE-2
           INITIALIZE G2 ALL TO VALUE
           DISPLAY "6[" M2(1 1) M2(1 2) M2(1 3) "|"
                        M2(2 1) M2(2 2) M2(2 3) "]"

           PERFORM SCRAMBLE-2
           INITIALIZE G2
           DISPLAY "7[" M2(1 1) M2(1 2) M2(1 3) "|"
                        M2(2 1) M2(2 2) M2(2 3) "]"
           GOBACK.
       SCRAMBLE-1.
           MOVE "ZZ" TO T1(1) T1(2) T1(3) T1(4)
           MOVE 7 TO N1.
       SCRAMBLE-2.
           MOVE 9 TO M2(1 1) M2(1 2) M2(1 3)
           MOVE 9 TO M2(2 1) M2(2 2) M2(2 3).
END PROGRAM PB418TV.
*>--- test
*> id: pb418_initialize_table_value_shapes
*> rules: [GR-14.9.20.4-5, GR-14.9.20.4-6]
*> accept: [2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB418TVS.
      *> kb/Work PB418 — the OCCURRENCE-KEY shapes of ISO 14.9.20.4 GR5c1c / GR6a3. The 2002 golden
      *> (conformance-suite/cases/14.9.20-INITIALIZE/pb418_initialize_table_value_arms.cob) pins the GR5c/GR6 arm SELECTION; this one
      *> pins that the occurrence a Format-2 (table) VALUE is keyed by is identified on every lane the expansion
      *> can reach it through - a loop the walk introduced, a DYNAMIC-capacity loop, an OCCURS DEPENDING loop, and
      *> a subscript identifier-1 supplied itself, with a literal and with a run-time value.
      *>
      *> GR5c1c: "A table format VALUE clause is specified in the data description entry of the elementary item
      *>   and that VALUE clause specifies a value for the particular occurrence of the elementary data item."
      *> GR6a3: "If the data item is a table element, the literal in the VALUE clause that corresponds to the
      *>   occurrence being initialized determines the sending-operand."
      *> GR5b1/b2: a possible receiving item is one "explicitly referenced by identifier-1" or "contained within
      *>   the group data item referenced by identifier-1 ... each occurrence ... is a possible receiving-operand".
      *> GR8: "For a variable-occurrence data item, the number of occurrences initialized is determined by the
      *>   rules of the OCCURS clause for a receiving data item" -> 13.18.38.4 GR8a, the CURRENT count, when
      *>   data-name-1 is outside identifier-1's group.
      *> GR10: "When a group containing a dynamic-capacity table is initialized, all the elements of the table up
      *>   to current capacity, if any, are initialized ... and the current capacity of the table is left
      *>   unchanged."
      *> 13.18.63.3 SR18/SR20 put the VALUE on an entry SUBORDINATE to the OCCURS and key it by one subscript per
      *>   OCCURS clause "for the subject of the entry or superordinate to that entry"; 13.18.63.4 GR13 reuses a
      *>   short literal list cyclically, GR14 implies TO (max), GR16a raises a dynamic table's initial capacity.
      *>
      *> EXPECTED, DERIVED FROM THE RULES ABOVE AND WRITTEN DOWN BEFORE THE RUN:
      *>   1[AB|CD|AB]              SR18's subordinate arm: the VALUE is on S-X, the OCCURS on S-TAB, so the key
      *>                            is the loop the walk enters at the PARENT. No TO -> GR14 implies TO (3); two
      *>                            literals over three occurrences -> GR13's cyclic AB, CD, AB. Every occurrence
      *>                            is keyed, so GR5c1c qualifies all three and GR6a3 restores each.
      *>   2[0000000003][AB|CD|AB]  a DYNAMIC-capacity table. GR16a opened it at capacity 3 (D-X's TO (3), inside
      *>                            the OCCURS [1,4]); GR10 initializes the elements up to that capacity and
      *>                            leaves the capacity itself unchanged, so D-CAP still reads 3.
      *>   3[AB|CD]                 an OCCURS DEPENDING table whose data-name-1 (O-N = 2) is OUTSIDE identifier-1:
      *>                            13.18.38.4 GR8a bounds the receivers at the CURRENT count, so occurrence 3 is
      *>                            not a receiving-operand at all even though the clause keys it (GR14's implied
      *>                            TO (3) and GR13's cyclic reuse give 1/2/3 the literals AB/CD/AB).
      *>   4[ZZ|CD|ZZ]              identifier-1 IS one occurrence (GR5b1, literal subscript 2): only S-X(2) is a
      *>                            possible receiving-operand, and GR5c1c keys it to the second literal, CD.
      *>                            Occurrences 1 and 3 keep the ZZ the program moved in.
      *>   5[ZZ|CD|ZZ]              the same statement with a RUN-TIME subscript (IX = 2). The occurrence is not a
      *>                            bind-time constant, so the GR5c1c test is emitted rather than folded - and the
      *>                            answer has to be identical to line 4.
      *>   6[AB|CD|AB|  ]           GR6a beats GR6c on the ODO lane too: with O-N raised to 4 every occurrence is a
      *>                            receiving-operand; 1-3 are keyed by the clause (GR14's implied TO (3), GR13's
      *>                            cyclic AB/CD/AB) and take GR6a3's literal, while occurrence 4 is keyed by
      *>                            nothing, qualifies only through the DEFAULT phrase (GR5c3) and takes GR6c's
      *>                            "Figurative constant alphanumeric SPACES".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S-G.
           05 S-TAB OCCURS 3.
               10 S-X PIC X(2) VALUES ARE "AB" "CD" FROM (1).
       01 D-G.
           05 D-TAB OCCURS DYNAMIC CAPACITY IN D-CAP FROM 1 TO 4.
               10 D-X PIC X(2) VALUES ARE "AB" "CD" FROM (1) TO (3).
       01 O-N PIC 9 VALUE 2.
       01 O-G.
           05 O-T PIC X(2) OCCURS 1 TO 4 DEPENDING ON O-N
               VALUES ARE "AB" "CD" FROM (1) TO (3).
       01 IX PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ZZ" TO S-X(1) S-X(2) S-X(3)
           INITIALIZE S-G ALL TO VALUE
           DISPLAY "1[" S-X(1) "|" S-X(2) "|" S-X(3) "]"

           MOVE "ZZ" TO D-X(1) D-X(2) D-X(3)
           INITIALIZE D-G ALL TO VALUE
           DISPLAY "2[" D-CAP "][" D-X(1) "|" D-X(2) "|" D-X(3) "]"

           MOVE "ZZ" TO O-T(1) O-T(2)
           INITIALIZE O-G ALL TO VALUE
           DISPLAY "3[" O-T(1) "|" O-T(2) "]"

           MOVE "ZZ" TO S-X(1) S-X(2) S-X(3)
           INITIALIZE S-X(2) ALL TO VALUE
           DISPLAY "4[" S-X(1) "|" S-X(2) "|" S-X(3) "]"

           MOVE "ZZ" TO S-X(1) S-X(2) S-X(3)
           INITIALIZE S-X(IX) ALL TO VALUE
           DISPLAY "5[" S-X(1) "|" S-X(2) "|" S-X(3) "]"

           MOVE 4 TO O-N
           MOVE "ZZ" TO O-T(1) O-T(2) O-T(3) O-T(4)
           INITIALIZE O-G ALL TO VALUE THEN TO DEFAULT
           DISPLAY "6[" O-T(1) "|" O-T(2) "|" O-T(3) "|" O-T(4) "]"
           GOBACK.
END PROGRAM PB418TVS.
*>--- test
*> id: pb418_initialize_value_categorical
*> rules: [GR-14.9.20.4-5, GR-14.9.20.4-6]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB418CAT.
      *> kb/Work PB418 — ISO 14.9.20.4 GR5c1a, the CATEGORICAL alternative of the VALUE phrase's qualification
      *> test, at the introduction edition of every construct it needs (COBOL-2002).
      *>
      *> GR5c1: "The VALUE phrase is specified, the category of the elementary data item is one of the categories
      *> specified or implied in the VALUE phrase, and one of the following is true:
      *>    a. Either the category of the elementary data item is data-pointer, message-tag, object-reference,
      *>       or program-pointer, or
      *>    b. A data-item format VALUE clause is specified in the data description entry of the elementary
      *>       data item."
      *> GR2 makes ALL "as if all of the categories listed in category-name were specified".
      *> GR6a1: "If the category of the receiving-operand is data-pointer, function-pointer, message-tag, or
      *> program-pointer, the sending-operand is the predefined address NULL"; GR6a2: "If the category of the
      *> receiving-operand is object-reference, the sending-operand is the predefined object reference NULL".
      *> GR4: for those categories "the implicit statement is: SET receiving-operand TO sending-operand".
      *>
      *> WHY GR5c1a EXISTS, and why it cannot be replaced by GR5c1b: these categories can never carry a VALUE
      *> clause. 13.18.63.3 SR9 - "The VALUE clause shall not be specified if a USAGE clause with a phrase of
      *> FUNCTION-POINTER, MESSAGE-TAG, OBJECT-REFERENCE, or PROGRAM-POINTER is also specified" - and for a plain
      *> USAGE POINTER the only writable value is the predefined address NULL, which 8.4.3.10.3 SR1a permits
      *> "only as a sending operand in an INITIALIZE or a SET statement", as an argument, or in a relation
      *> condition. Reading GR5c1b as the whole premise therefore left this arm 100% dead and a pointer silently
      *> kept its old address across INITIALIZE ... ALL TO VALUE.
      *>
      *> EXPECTED, DERIVED FROM THE RULES ABOVE AND WRITTEN DOWN BEFORE THE RUN:
      *>   1[NULL]              P1 is SET to an address, then GR5c1a qualifies it and GR6a1 nulls it.
      *>   2[NULL]              the same for USAGE PROGRAM-POINTER (GR5c1a + GR6a1).
      *>   3[NULL]              the same for USAGE OBJECT REFERENCE (GR5c1a + GR6a2).
      *>   4[NULL|QQQ|VVV]      inside a group: the pointer member is nulled by GR5c1a/GR6a1; TP-X carries NO
      *>                        VALUE clause and is category alphanumeric, so GR5c1a is false, GR5c1b and GR5c1c
      *>                        are false, and GR5c2/c3/c4 are all false under a bare ALL TO VALUE - it is NOT a
      *>                        receiving-operand and keeps QQQ; TP-V has a data-item format VALUE clause, so
      *>                        GR5c1b qualifies it and GR6a3 restores VVV.
      *>   5[NULL]              CONTROL - the bare COBOL-85 form reaches the same receiver through GR5c4 and
      *>                        GR6c's "Data-pointer | Predefined address NULL" row, proving the SET-to-NULL
      *>                        machinery was live before line 1 accused the VALUE arm.
      *>   6[SET]               CONTROL IN THE OPPOSITE DIRECTION - REPLACING ALPHANUMERIC alone names a category
      *>                        the pointer is not, so GR5c2 fails, GR5c1 fails (no VALUE phrase) and GR5c4 fails
      *>                        (a REPLACING phrase IS specified): the pointer keeps its address.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB418CL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TGT-A PIC X(4) VALUE "ABCD".
       01 P1 USAGE POINTER.
       01 PP USAGE PROGRAM-POINTER.
       01 O1 USAGE OBJECT REFERENCE PB418CL.
      *> 13.18.60.3 SR14 lets a USAGE POINTER item stand below level 01 only under a STRONG type declaration.
       01 PB418T IS TYPEDEF STRONG.
           05 TP-P USAGE POINTER.
           05 TP-X PIC X(3).
           05 TP-V PIC X(3) VALUE "VVV".
       01 GV TYPE PB418T.
       PROCEDURE DIVISION.
       MAIN.
           SET P1 TO ADDRESS OF TGT-A
           INITIALIZE P1 ALL TO VALUE
           IF P1 = NULL THEN DISPLAY "1[NULL]" ELSE DISPLAY "1[SET]" END-IF

           SET PP TO ENTRY "PB418SUB"
           INITIALIZE PP ALL TO VALUE
           IF PP = NULL THEN DISPLAY "2[NULL]" ELSE DISPLAY "2[SET]" END-IF

           INVOKE PB418CL "NEW" RETURNING O1
           INITIALIZE O1 ALL TO VALUE
           IF O1 = NULL THEN DISPLAY "3[NULL]" ELSE DISPLAY "3[SET]" END-IF

           SET TP-P OF GV TO ADDRESS OF TGT-A
           MOVE "QQQ" TO TP-X OF GV
           MOVE "WWW" TO TP-V OF GV
           INITIALIZE GV ALL TO VALUE
           IF TP-P OF GV = NULL
               THEN DISPLAY "4[NULL|" TP-X OF GV "|" TP-V OF GV "]"
               ELSE DISPLAY "4[SET|" TP-X OF GV "|" TP-V OF GV "]"
           END-IF

           SET P1 TO ADDRESS OF TGT-A
           INITIALIZE P1
           IF P1 = NULL THEN DISPLAY "5[NULL]" ELSE DISPLAY "5[SET]" END-IF

           SET P1 TO ADDRESS OF TGT-A
           INITIALIZE P1 REPLACING ALPHANUMERIC DATA BY "ZZZZ"
           IF P1 = NULL THEN DISPLAY "6[NULL]" ELSE DISPLAY "6[SET]" END-IF
           GOBACK.
       END PROGRAM PB418CAT.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB418SUB.
       PROCEDURE DIVISION.
       S-MAIN.
           CONTINUE.
       END PROGRAM PB418SUB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB418CL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       M-MAIN.
           DISPLAY "PINGED".
       END METHOD PING.
       END OBJECT.
       END CLASS PB418CL.
*>--- test
*> id: pb3597_bit_run_tail_beside_a_redefines_canonical
*> rules: [GR-14.9.20.4-5, GR-14.9.25.4-4]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3597 - THE IMPLICIT FILLER AFTER A RUN OF BIT ITEMS THAT HOLDS THE CANONICAL OF A REDEFINES CLASS IS DATA OF
      *> THE GROUP.  ISO 8.5.1.6.3: the bit positions that complete the characters the bit items occupy, "as needed to
      *> increase the number of bits to fill an integral number of characters", are "implicitly described as a filler
      *> elementary bit data item".  A group MOVE writes them (14.9.25.4 GR4: the group is moved "exactly as if it were an
      *> alphanumeric to alphanumeric elementary move", so its bytes are stored as they are) and a read of the group gives
      *> them back; ISO 14.9.20.4 5) a) 2.: "If the FILLER phrase is not specified, elementary data items with an explicit or
      *> implicit FILLER clause" are not receiving operands, so a bare INITIALIZE leaves them and WITH FILLER resets them.
      *> The compiler lost the tail whenever one of the run's items is the subject of a REDEFINES (13.18.44.4 GR1 lays the
      *> redefining item over the first bits of it): the tail was stored nowhere, so the MOVE read back zero and WITH FILLER
      *> had nothing to reset.  The shapes: G1 the canonical continues the run, G2 it leads the run, G3 it sits inside the
      *> run with a bit item after it.  (The redefining items have no storage of their own and are not touched.)
      *>
      *> HOW EACH LEG CAN FAIL.  Every value is read as a byte through FUNCTION ORD (byte + 1).  A tail that is not stored
      *> reads zero after the MOVE (the "move" legs print 65 where the rule requires 66); a tail that a bare INITIALIZE reset
      *> reads zero where the rule requires the moved bits (the "bare" legs print 1 for 2); a tail that INITIALIZE WITH FILLER
      *> did not reach keeps its moved bits where the rule requires zero (the "with" legs print 2 for 1).
      *>
      *> DERIVATION (high-order bit first; "A" = 0x41 = 01000001, "B" = 0x42; a MOVE of "AB" to a two-character group writes
      *> its two bytes, 14.9.25.4 GR4):
      *>   G1  M1 PIC 1(2), M2 PIC 1(3) (redefined by M2R), then PIC X: the run is 5 bits, 3 filler bits complete the byte.
      *>       Byte 1 = 01 000 001: M1 = 01, M2 = 000, filler = 001.  ORD 66,67.  Bare INITIALIZE zeroes M1, M2 and the
      *>       character, the filler keeps 001: byte 1 = 00000001, the character is a space -> ORD 2,33.  WITH FILLER zeroes
      *>       the filler too: byte 1 = 0 -> ORD 1,33.
      *>   G2  K1 PIC 1(3) (redefined by K1R) then K2 PIC 1(2) then PIC X: the same 5 bits, the same bytes -> 66,67 / 2,33 / 1,33.
      *>   G3  N1 PIC 1(2), N2 PIC 1(3) (redefined by N2R), N3 PIC 1, then PIC X: 6 bits and 2 filler bits.  Byte 1 = 01 000 0 01:
      *>       N3 = 0, filler = 01.  Bare: 00000001 -> 2,33; with the filler: 0 -> 1,33.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3597TAIL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 M1 PIC 1(2) USAGE BIT.
          05 M2 PIC 1(3) USAGE BIT.
          05 M2R REDEFINES M2 PIC 1(2) USAGE BIT.
          05 X1 PIC X.
       01 G2.
          05 K1 PIC 1(3) USAGE BIT.
          05 K1R REDEFINES K1 PIC 1(3) USAGE BIT.
          05 K2 PIC 1(2) USAGE BIT.
          05 X2 PIC X.
       01 G3.
          05 N1 PIC 1(2) USAGE BIT.
          05 N2 PIC 1(3) USAGE BIT.
          05 N2R REDEFINES N2 PIC 1(2) USAGE BIT.
          05 N3 PIC 1 USAGE BIT.
          05 X3 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO G1
           DISPLAY "G1 move " FUNCTION ORD(G1(1:1)) "," FUNCTION ORD(G1(2:1))
           INITIALIZE G1
           DISPLAY "G1 bare " FUNCTION ORD(G1(1:1)) "," FUNCTION ORD(G1(2:1))
           MOVE "AB" TO G1
           INITIALIZE G1 WITH FILLER
           DISPLAY "G1 with " FUNCTION ORD(G1(1:1)) "," FUNCTION ORD(G1(2:1))
           MOVE "AB" TO G2
           DISPLAY "G2 move " FUNCTION ORD(G2(1:1)) "," FUNCTION ORD(G2(2:1))
           INITIALIZE G2
           DISPLAY "G2 bare " FUNCTION ORD(G2(1:1)) "," FUNCTION ORD(G2(2:1))
           MOVE "AB" TO G2
           INITIALIZE G2 WITH FILLER
           DISPLAY "G2 with " FUNCTION ORD(G2(1:1)) "," FUNCTION ORD(G2(2:1))
           MOVE "AB" TO G3
           DISPLAY "G3 move " FUNCTION ORD(G3(1:1)) "," FUNCTION ORD(G3(2:1))
           INITIALIZE G3
           DISPLAY "G3 bare " FUNCTION ORD(G3(1:1)) "," FUNCTION ORD(G3(2:1))
           MOVE "AB" TO G3
           INITIALIZE G3 WITH FILLER
           DISPLAY "G3 with " FUNCTION ORD(G3(1:1)) "," FUNCTION ORD(G3(2:1))
           GOBACK.
END PROGRAM PB3597TAIL.
*>--- test
*> id: pb4512_initialize_to_value_edited_receivers
*> rules: [GR-14.9.20.4-6]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4512EV.
      *> kb/Work PB4512 -- ISO 14.9.20.4 GR6 a) 3., at the introduction edition of the TO VALUE phrase (COBOL-2002).
      *>   cite.py: OK  §2023:14.9.20.4 GR6a.3  (General rules)
      *>   "the sending-operand is determined by the literal in the VALUE clause specified in the data description
      *>   entry of the data item" and, as GR6 a) 3. words the result, it "produces the same result as the initial
      *>   value of the data item as produced by the application of the VALUE clause".
      *> The initial value of a VALUE clause is NOT edited, justified or blanked:
      *>   cite.py: OK  §2023:13.18.63.4 GR7  (General rules)
      *>   "initialization is not affected by a JUSTIFIED clause and no editing takes place"
      *>   cite.py: OK  §2023:13.18.63.4 GR8  (General rules)
      *>   "the BLANK WHEN ZERO clause has no effect on initialization" (an alphanumeric or national literal)
      *>   cite.py: OK  §2023:13.18.63.3 SR11  (Syntax rules)
      *>   "Editing characters in a picture character-string for a numeric-edited data item are used in editing of the
      *>   initial value when ... the literal is numeric."
      *> So INITIALIZE ... ALL TO VALUE must leave each item holding exactly its initial value, and an edited
      *> receiver must not have its VALUE literal edited a second time: E1 PIC XXBXX VALUE "AB CD" is [AB CD]
      *> (a second edit would give [AB  C]), E2 PIC ZZ9.99 VALUE " 12.50" is [ 12.50] (a second edit [250.00]),
      *> E3 PIC X/XX VALUE "Q/RS" is [Q/RS] (a second edit [Q//R]).
      *> J1 JUSTIFIED RIGHT is not right-aligned by initialization: [AB   ].
      *> B1 BLANK WHEN ZERO with the alphanumeric "0000" keeps [0000]. E5 is a national-edited item. T(1..3) are
      *> the table-format arm (GR6 a) 3. "the literal ... that corresponds to the occurrence being initialized").
      *> Every item is overwritten with ALL "Z" first, so a store that never happens shows [Z...] and a
      *> store that edits shows the doubled edit. Each leg can fail: the START line proves the declaration value,
      *> the INIT line proves INITIALIZE restores the same one, and the SUBSET line proves the single-occurrence
      *> receiver (subscripted by a data item) takes its own occurrence's literal.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-GRP.
          05 E1 PIC XXBXX VALUE "AB CD".
          05 E2 PIC ZZ9.99 VALUE " 12.50".
          05 E3 PIC X/XX VALUE "Q/RS".
          05 J1 PIC X(5) JUSTIFIED RIGHT VALUE "AB".
          05 B1 PIC ZZZ9 BLANK WHEN ZERO VALUE "0000".
          05 E5 PIC NNBNN VALUE N"AB CD".
          05 T PIC XXBXX OCCURS 3
                VALUES ARE "AB CD" "EF GH" "IJ KL" FROM (1) TO (3).
       01 WS-I PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START [" E1 "][" E2 "][" E3 "][" J1 "][" B1 "][" E5 "]"
           DISPLAY "START [" T(1) "][" T(2) "][" T(3) "]"
           MOVE ALL "Z" TO WS-GRP
           INITIALIZE WS-GRP ALL TO VALUE
           DISPLAY "INIT  [" E1 "][" E2 "][" E3 "][" J1 "][" B1 "][" E5 "]"
           DISPLAY "INIT  [" T(1) "][" T(2) "][" T(3) "]"
           MOVE ALL "Z" TO WS-GRP
           INITIALIZE T(WS-I) ALL TO VALUE
           DISPLAY "SUBSET [" T(1) "][" T(2) "][" T(3) "]"
           GOBACK.
END PROGRAM PB4512EV.
*>--- test
*> id: pb4512_initialize_to_value_numeric_literal_in_edited
*> rules: [GR-14.9.20.4-6]
*> accept: [2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4512NL.
      *> kb/Work PB4512 -- ISO 14.9.20.4 GR6 a) 3., the NUMERIC-literal arm, at the edition (COBOL-2023,
      *> 13.18.63.3 SR6) that admits a numeric literal as the VALUE of a numeric-edited item.
      *>   cite.py: OK  §2023:14.9.20.4 GR6a.3  (General rules)
      *>   cite.py: OK  §2023:13.18.63.3 SR11  (Syntax rules)
      *>   "Editing characters in a picture character-string for a numeric-edited data item are used in editing of the
      *>   initial value when the data item is initialized and the literal is numeric."
      *> The initial value of N1 PIC ZZ9.99 VALUE 12.5 is the EDITED image [ 12.50]; INITIALIZE ... TO VALUE restores
      *> exactly that, not the number's digits (a store of the unedited literal text would give [12.5  ] or similar).
      *> N2 VALUE ZERO is the edited zero [  0.00]; N3 PIC ZZZ9 BLANK WHEN ZERO VALUE 0 is blank, because the
      *> literal is numeric so BLANK WHEN ZERO applies (GR8 excludes only alphanumeric and national literals).
      *>   cite.py: OK  §2023:13.18.63.4 GR8  (General rules)
      *> Each item is first overwritten with ALL "Z", so a store that never happens shows [ZZZZZZ].
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-GRP.
          05 N1 PIC ZZ9.99 VALUE 12.5.
          05 N2 PIC ZZ9.99 VALUE ZERO.
          05 N3 PIC ZZZ9 BLANK WHEN ZERO VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START [" N1 "][" N2 "][" N3 "]"
           MOVE ALL "Z" TO WS-GRP
           INITIALIZE WS-GRP ALL TO VALUE
           DISPLAY "INIT  [" N1 "][" N2 "][" N3 "]"
           GOBACK.
END PROGRAM PB4512NL.
*>--- test
*> id: initialize_dynamic_length
*> rules: [GR-14.9.20.4-7]
*> accept: [2014]
*> portable: unverified
*>---
      *> CA1 (CONFORMANCE-FIX-QUEUE): INITIALIZE of a dynamic-length elementary item sets its LENGTH to zero,
      *> ISO 14.9.20.4 GR7 — overriding the GR6c figurative SPACE fill. Pre-fix, INITIALIZE ran an implicit
      *> MOVE SPACE and left the item at length 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITDYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC X DYNAMIC LENGTH LIMIT IS 30.
       01 WS-N PIC 9(2).
       PROCEDURE DIVISION.
           MOVE "HELLO" TO WS-D.
           INITIALIZE WS-D.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "LEN=" WS-N.
           GOBACK.
END PROGRAM INITDYN.
*>--- test
*> id: pb418-initialize-dynamic-length-2002
*> rules: [GR-14.9.20.4-7]
*> portable: unverified
*>---
      *> kb/Work PB418 — the edition floor under the D-DL1 determination's positive witness
      *> (conformance:cases/14.9.20-INITIALIZE/pb418_initialize_dynamic_length_senders). ISO 14.9.20.4 GR7's subject is a
      *> "dynamic-length elementary item", which 8.5.1.10 / 13.18.19 introduce in COBOL-2014, so at COBOL-85 and
      *> COBOL-2002 the rule has no population at all and the DECLARATION is what has to be refused — before any
      *> question about which sending-operand arm GR7 reaches can be asked. COBOL0900 is the version gate.
      *> The INITIALIZE ... ALL TO VALUE below is itself COBOL-2002 (COBOL0831 covers it at 85), which is why
      *> both editions are named: the DYNAMIC LENGTH clause is what neither of them admits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB418N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DV PIC X DYNAMIC LENGTH LIMIT IS 30 VALUE "hello".
       PROCEDURE DIVISION.
           INITIALIZE DV ALL TO VALUE
           DISPLAY "[" DV "]"
           STOP RUN.
*>--- test
*> id: pb330_open_single_file_imp1
*> rules: [SR-14.9.20.3-2, SR-14.9.27.3-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> ONE OPERAND IN IMPERATIVE-STATEMENT-1 IS CONFORMING (kb/Work PB330, PB417).
      *> ISO 14.9.27.3 SR3 bans an OPEN that "specifies file-name-1 more
      *> than once" and 14.9.20.3 SR2 requires that "Identifier-1 shall be
      *> specified only once" in imperative-statement-1 of an
      *> exception-checking PERFORM. Each ban counts operands, so ONE
      *> file-name / ONE identifier-1 per statement is legal there, and a
      *> multi-operand OPEN in a WHEN body is outside the ban's region.
      *> DERIVATION - no exception occurs, so no WHEN body runs (14.9.28.4).
      *>  . OPEN OUTPUT F1 then OPEN OUTPUT F2: '00' each (9.1.13.2 rule 1).
      *>  . INITIALIZE N (PIC 9 VALUE 7) then INITIALIZE M: both become 0
      *>    (14.9.20.4 GR6 c): a numeric receiving-operand takes ZEROES).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB330POS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb330p1.txt" FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "pb330p2.txt" FILE STATUS IS S2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X(5).
       FD F2.
       01 R-F2 PIC X(5).
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 S2 PIC XX.
       01 N  PIC 9 VALUE 7.
       01 M  PIC 9 VALUE 8.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               OPEN OUTPUT F1
               OPEN OUTPUT F2
               INITIALIZE N
               INITIALIZE M
           WHEN EXCEPTION F1
               OPEN OUTPUT F1 F2
           END-PERFORM.
           DISPLAY "S1=" S1 " S2=" S2 " N=" N " M=" M.
           CLOSE F1 F2.
           GOBACK.
END PROGRAM PB330POS.
