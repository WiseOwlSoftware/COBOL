*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb178_convert_any_redefines_group
*> rules: [GR-13.18.44.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB178. FUNCTION CONVERT's ANY source format over a Tier-B REDEFINES group VIEW.
      *>
      *> §2023:15.19.3 AR7: "When the source-format is ANY, argument-1 shall be of any usage, except index,
      *> message-tag, object reference, pointer, function-pointer or program-pointer. It is not necessary for
      *> the contents to be valid according to the usage" — the exclusion list is keyed on USAGE and names only
      *> the address/index shapes, so a GROUP is legal argument-1 and r7 asks for its RAW STORAGE.
      *> §2023:13.18.44.4 GR1: "Storage association for the subject of the entry starts at the first bit of the data
      *> item referenced by data-name-2 and continues over an area sufficient to contain the number of bits
      *> required by the data item referenced by the subject of the entry" — a REDEFINES view IS the same
      *> storage, so its raw-storage image is the redefined item's bytes, never a second encoding.
      *>
      *> THE DEFECT: StorageImage.Of's group arm spelled `{Read(p)}.AsImage()` itself and had no
      *> RedefViewPlace arm, while a Tier-B view's Read() is ALREADY the (offset, width) character window — so it
      *> emitted `CobolStr.RefMod(_redef_A, 1, 8).AsImage()`, a backend CS1061 on `string`. The PB176 capability
      *> guard did not help: it is the WRONG AXIS — the shape IS image-capable; the READ is already a window.
      *> The fix routes it through PlaceRenderer.SendingGroupImage, THE ONE reader, whose doc-comment already
      *> stated the law ("a consumer that spells .AsImage() itself is wrong for the window shape").
      *> Held by tests/WiseOwl.Cobol.Tests.Unit/BoundaryImageChannelTests.cs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB178CVRD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(8) VALUE "ABCDEFGH".
       01 B REDEFINES A.
          05 B1 PIC X(4).
          05 B2 PIC X(4).
       01 C PIC X(6).
       01 D REDEFINES C.
          05 D1 PIC X(4).
          05 D2 PIC S9(4) COMP.
       01 NN PIC 9 VALUE 2.
       01 BODO BASED.
          05 BF1 PIC X(2).
          05 BT OCCURS 1 TO 5 DEPENDING ON NN PIC X(3).
       01 R PIC X(20).
       PROCEDURE DIVISION.
       MAIN.
      *> LEG 1 - THE DEFECT. B is a Tier-B group VIEW over A's eight characters; r7 + GR1 give the eight
      *> Latin-1 code points of "ABCDEFGH" = 41 42 43 44 45 46 47 48.
           MOVE FUNCTION CONVERT(B ANY ANUM HEX) TO R.
           DISPLAY "L1=" R.
      *> LEG 2 - the arm that was already right and must stay right: an ELEMENTARY Tier-B view reaches
      *> StorageImage.Of's Pic switch, not the group arm. "ABCD" = 41 42 43 44.
           MOVE FUNCTION CONVERT(B1 ANY ANUM HEX) TO R.
           DISPLAY "L2=" R.
      *> LEG 3 - FLIP THE AXIS THE FIRST TWO LEGS HOLD FIXED: a Tier-B group view containing a PIC S9(4) COMP
      *> leaf (the PB164-widened shape). Proves the fix routes by PLACE SHAPE, not by leaf category. The window
      *> is D1's four characters "WXYZ" (57 58 59 5A) then D2's radix-2 bytes for 258 (§2023:13.18.60.4 GR4/GR11
      *> leave the representation implementor-defined; WiseOwl COBOL's determination is big-endian two's complement
      *> of the storage width - docs/CONFORMANCE.md items 205-215) = 01 02.
           MOVE "WXYZ" TO D1.
           MOVE 258 TO D2.
           MOVE FUNCTION CONVERT(D ANY ANUM HEX) TO R.
           DISPLAY "L3=" R.
      *> LEG 4 - the OdoGroupPlace-over-RedefViewPlace shape (a BASED record is also string-canonical). §2023:13.18.38.4
      *> GR8a: data-name-1 is OUTSIDE the group, so only the CURRENT-count part is used - 2 + 2x3 = 8 characters,
      *> "AB" + "ccc" + "ddd" = 41 42 63 63 63 64 64 64. The MAXIMUM image (17) would be the wrong answer.
           ALLOCATE BODO.
           MOVE "AB" TO BF1.
           MOVE "ccc" TO BT(1).
           MOVE "ddd" TO BT(2).
           MOVE FUNCTION CONVERT(BODO ANY ANUM HEX) TO R.
           DISPLAY "L4=" R.
           GOBACK.
       END PROGRAM PB178CVRD.
*>--- test
*> id: pb1933_redefines_in_dynamic_table
*> rules: [GR-13.18.44.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1933 - a REDEFINES whose redefined item lies within an OCCURS
      *> DYNAMIC table. ISO 13.18.44.3 SR5: "data-name-2 may be subordinate to an
      *> item whose data description entry contains an OCCURS clause", and
      *> 13.18.44.4 GR1: "Storage association for the subject of the entry starts
      *> at the first bit of the data item referenced by data-name-2", so each
      *> occurrence of T has its own B over its own A.
      *> A store into an occurrence past the current capacity creates it (8.5.1.9.3
      *> - "the capacity of the table is increased"), whichever description of the
      *> occurrence's storage the store names.
      *> MEASURED BEFORE THE FIX: every reference to A(n), B1(n) or B2(n) drew
      *> COBOL0899 as a receiver and COBOL1756 (a run-time abort) as a
      *> sender - the class's backing was not reachable through a dynamic table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1933DYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T OCCURS DYNAMIC CAPACITY IN C FROM 2 TO 5.
             10 A PIC X(4).
             10 B REDEFINES A.
                15 B1 PIC X(2).
                15 B2 PIC 99.
       PROCEDURE DIVISION.
      *> 1 - a store through A is read through B, and back.
           MOVE "ab12" TO A (2).
           DISPLAY "B=" B1 (2) "/" B2 (2).
           MOVE "zz" TO B1 (2).
           ADD 5 TO B2 (2).
           DISPLAY "A=" A (2).
      *> 2 - a store through the REDEFINES view into an occurrence past the
      *> current capacity creates that occurrence.
           MOVE "cd" TO B1 (4).
           MOVE 34 TO B2 (4).
           DISPLAY "CAPACITY=" C.
           DISPLAY "A4=" A (4).
           GOBACK.
END PROGRAM PB1933DYN.
*>--- test
*> id: pb203_redefines_bit_window
*> rules: [GR-13.18.44.4-2, FMT-13.18.44.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB203 - a USAGE BIT member of a REDEFINES class holds BIT positions of the shared area, not
      *> the characters of the byte that contains them. ISO 13.18.44.4 GR1 states the association in BITS:
      *> "Storage association for the subject of the entry starts at the first bit of the data item referenced
      *> by data-name-2 and continues over an area sufficient to contain the number of bits required by the
      *> data item referenced by the subject of the entry." 13.18.29.4 GR1 b) makes a bit group "an elementary
      *> data item of usage bit ... described with PICTURE 1(m), where m is the bit length of the group" and
      *> GR1 c) sends its members through 8.5.1.6.3, whose rule 1 puts two same-level bit items at successive
      *> BIT positions - so they SHARE a byte. 14.6.8.6's own NOTE settles it: "When an item is of usage bit,
      *> the item is not necessarily aligned on a byte boundary and the item need not occupy an integral
      *> number of bytes."
      *> BEFORE: the bit-group shapes failed BACKEND compilation (four CS0103 - a dead record-struct type was
      *> emitted for a group the physical model had collapsed into the class backing, and its AsBits() named
      *> the suppressed subordinates), while the elementary and sub-byte shapes compiled and answered the raw
      *> CHARACTER of the containing byte.
      *> ⛔ EVERY BIT LEG BELOW IS PAIRED WITH ITS NO-REDEFINES CONTROL. The claim is not "some bits come out"
      *> but "the redefines lane and the ordinary lane give the SAME answer", which is what one shared storage
      *> area means; a control that drifts is the failure this file exists to catch.
      *> Expected values are computed from the character repertoire: 'A'=x41=01000001, 'B'=x42=01000010,
      *> 'H'=x48=01001000, 'I'=x49=01001001, 'a'=x61=01100001, 'b'=x62=01100010, 'c'=x63=01100011,
      *> 'X'=x58=01011000, 'Y'=x59=01011001 - high-order bit first (8.5.1.6.3's "first bit position").
      *> EDITIONS - MEASURED, not assumed. GROUP-USAGE and boolean data are both COBOL-2002 introductions
      *> (constructs.json group-usage-2002 / boolean-data-2002), and this file's output is BYTE-IDENTICAL at
      *> --std 2002, 2014 and 2023; at --std 85 every leg is refused COBOL0900 ("GROUP-USAGE clause requires
      *> COBOL-2002" / "boolean data (PICTURE symbol 1 / USAGE BIT) requires COBOL-2002") plus COBOL1502 for
      *> FUNCTION BYTE-LENGTH. The fix changes storage association, never the edition gate, so the corpus keeps
      *> ONE copy - a byte-identical 2002/2014 duplicate would test the gate a third time and nothing else.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB203BW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> a level-1 BIT GROUP redefining a character item (8.5.1.6.3: "a level 1 bit group [is aligned] at the
      *> first bit of a byte", so the association starts at A's first bit).
       01 A PIC X(2) VALUE "AB".
       01 BV REDEFINES A GROUP-USAGE BIT.
          05 BV1 PIC 1(8).
          05 BV2 PIC 1(8).
      *> an ELEMENTARY bit item redefining a character item. Same CLR carrier and same byte occupancy as P,
      *> which is exactly why this used to alias P's one CHARACTER field and print "A".
       01 P PIC X(1) VALUE "A".
       01 PB REDEFINES P PIC 1(8) USAGE BIT.
      *> two SUB-BYTE bit items that SHARE a byte (8.5.1.6.3 rule 1), followed by a character item that
      *> therefore starts at the NEXT byte - the shape a byte-granular offset walk displaces.
       01 S PIC X(2) VALUE "AB".
       01 SV REDEFINES S.
          05 F1 PIC 1(4) USAGE BIT.
          05 F2 PIC 1(4) USAGE BIT.
          05 CC PIC X(1).
       01 CTL.
          05 H1 PIC 1(4) USAGE BIT VALUE B"0100".
          05 H2 PIC 1(4) USAGE BIT VALUE B"0001".
          05 H3 PIC X(1) VALUE "B".
      *> a TABLE of sub-byte bit items: occurrences lie at successive BIT positions, so the subscript stride
      *> is 4 bits - not the 1 BYTE the item's ceil(n/8) occupancy would suggest.
       01 T PIC X(3) VALUE "abc".
       01 TV REDEFINES T.
          05 E PIC 1(4) USAGE BIT OCCURS 6.
       01 TCTL.
          05 TCE PIC 1(4) USAGE BIT OCCURS 6.
      *> the bit group as the CANONICAL, with an alphanumeric view over it - the same class, entered from the
      *> other side (13.18.44.4 GR2: "the data-name associated with any of those data description entries may
      *> be used to reference that storage area").
       01 K GROUP-USAGE BIT.
          05 K1 PIC 1(8) VALUE B"01001000".
          05 K2 PIC 1(8) VALUE B"01001001".
       01 KV REDEFINES K PIC X(2).
       PROCEDURE DIVISION.
      *> ===== the bit GROUP view: the crash shape, and its bit values =====
           DISPLAY "A1=[" A "] BV=[" BV "] BV1=[" BV1 "] BV2=[" BV2 "]".
      *> 15.50.4 r1 gives an elementary bit item its length in BOOLEAN positions, 15.14 its BYTES; a bit group
      *> keeps its as-if PICTURE 1(m) description under REDEFINES.
           DISPLAY "A2=" FUNCTION LENGTH(BV) " " FUNCTION BYTE-LENGTH(BV).
      *> ===== the ELEMENTARY bit view =====
           DISPLAY "A3=[" P "] PB=[" PB "]".
      *> ===== two sub-byte members sharing one byte, and the character member after them =====
           DISPLAY "A4=[" F1 "][" F2 "][" CC "]".
           DISPLAY "A4C=[" H1 "][" H2 "][" H3 "]".
      *> a store into ONE of the two members leaves the other, and the byte's other occupant, untouched -
      *> 14.6.8.6 transfers "into the corresponding boolean positions of the receiving data item".
           MOVE B"1111" TO F1.
           MOVE B"1111" TO H1.
           DISPLAY "A5=[" F1 "][" F2 "][" CC "]".
           DISPLAY "A5C=[" H1 "][" H2 "][" H3 "]".
      *> a SHORT boolean source zero-fills to the right (14.6.8.6).
           MOVE B"0" TO F2.
           MOVE B"0" TO H2.
           DISPLAY "A6=[" F1 "][" F2 "][" CC "]".
           DISPLAY "A6C=[" H1 "][" H2 "][" H3 "]".
      *> INITIALIZE walks the view member-by-member at the same bit positions (13.18.29.4 GR1 c).
           INITIALIZE SV.
           INITIALIZE CTL.
           DISPLAY "A7=[" F1 "][" F2 "][" CC "]".
           DISPLAY "A7C=[" H1 "][" H2 "][" H3 "]".
      *> ===== the sub-byte OCCURS stride =====
           MOVE "abc" TO T.
           MOVE B"0110" TO TCE(1).
           MOVE B"0001" TO TCE(2).
           MOVE B"0110" TO TCE(3).
           MOVE B"0010" TO TCE(4).
           MOVE B"0110" TO TCE(5).
           MOVE B"0011" TO TCE(6).
           DISPLAY "A8=[" E(1) E(2) E(3) E(4) E(5) E(6) "]".
           DISPLAY "A8C=[" TCE(1) TCE(2) TCE(3) TCE(4) TCE(5) TCE(6) "]".
           MOVE B"1111" TO E(3).
           MOVE B"1111" TO TCE(3).
           DISPLAY "A9=[" E(3) "][" E(4) "]".
           DISPLAY "A9C=[" TCE(3) "][" TCE(4) "]".
      *> ===== the whole bit-group receiver, and 8.4.3.3.4 GR5a's BIT-position reference modification =====
      *> "If the usage of identifier-1 is bit, positions used in evaluation are bit positions" - and a Tier-B
      *> window over a bit member already reads its boolean carrier, so the slice needs no second substrate.
           MOVE B"0100100001001001" TO BV.
           DISPLAY "B1=[" A "] BV1=[" BV1 "] BV2=[" BV2 "]".
           DISPLAY "B2=[" BV(1:3) "]".
           MOVE ALL B"0" TO BV(2:3).
           DISPLAY "B3=[" BV "]".
      *> a store through the SUBORDINATE shows through the group and through A - one storage area (GR2).
           MOVE B"11111111" TO BV2.
           DISPLAY "B4=[" BV "]".
      *> ===== entered from the other side: the bit group is the canonical, the character item the view =====
           DISPLAY "C1=[" K "] KV=[" KV "]".
           MOVE "XY" TO KV.
           DISPLAY "C2=[" K "] K1=[" K1 "] K2=[" K2 "]".
           GOBACK.
END PROGRAM PB203BW.
*>--- test
*> id: pb2518-redefines-in-unused-typedef
*> rules: [SR-13.18.44.3-10]
*> portable: unverified
*>---
      *> kb/Work PB2518 - ISO/IEC 1989:2023 section 13.18.44.3 SR10: "The entries giving the new descriptions of the
      *> storage area shall follow the entries defining the area of data-name-2, without intervening entries that
      *> define new storage areas."
      *>   cite.py --check 13.18.44.3 "without intervening entries that define new storage areas" -> OK  10)
      *> The REDEFINES rules are about the entries as WRITTEN, and a type declaration is written whether or not any
      *> entry says TYPE T: the declaration is where T's members are diagnosed. TYPEDEF is a 2002 clause, so the rule
      *> is asked from 2002. COBOL2739.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2518N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 A PIC X(2).
          05 C PIC X.
          05 B REDEFINES A PIC X(2).
       01 U PIC X.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb2518-redefines-past-intervening-storage
*> rules: [SR-13.18.44.3-10]
*> portable: unverified
*>---
      *> kb/Work PB2518 - ISO/IEC 1989:2023 section 13.18.44.3 SR10: "The entries giving the new descriptions of the
      *> storage area shall follow the entries defining the area of data-name-2, without intervening entries that
      *> define new storage areas."
      *>   cite.py --check 13.18.44.3 "without intervening entries that define new storage areas" -> OK  10)
      *> C defines a new storage area between A and B, so B REDEFINES A reaches past it. COBOL2739 (the entry-level
      *> rule family, Passes/ResolveRedefinesPass.cs). The positive twin is
      *> conformance/85/pb2518_redefines_only_redefinitions_between.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2518N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X(2).
          05 C PIC X.
          05 B REDEFINES A PIC X(2).
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb2518-redefines-past-intervening-storage-roots
*> rules: [SR-13.18.44.3-10]
*> portable: unverified
*>---
      *> kb/Work PB2518 - ISO/IEC 1989:2023 section 13.18.44.3 SR10: "The entries giving the new descriptions of the
      *> storage area shall follow the entries defining the area of data-name-2, without intervening entries that
      *> define new storage areas."
      *>   cite.py --check 13.18.44.3 "without intervening entries that define new storage areas" -> OK  10)
      *> The ROOT arm of the same rule: level-77 entries resolve data-name-2 among the roots of their section, not
      *> among a group's children, so the screen has to be asked there as well. COBOL2739.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2518N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 A PIC X(2).
       77 C PIC X.
       77 B REDEFINES A PIC X(2).
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb2518_redefines_past_non_storage_entries
*> rules: [SR-13.18.44.3-10]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB2518 - ISO/IEC 1989:2023 section 13.18.44.3 SR10: "The entries giving the new descriptions of the
      *> storage area shall follow the entries defining the area of data-name-2, without intervening entries that
      *> define new storage areas."
      *>   cite.py --check 13.18.44.3 "without intervening entries that define new storage areas" -> OK  10)
      *> A CONSTANT entry (13.10) describes no data item and a TYPEDEF entry (13.18.58) allocates no storage - it is a
      *> type declaration - so neither is an entry that defines a new storage area, and a level-01 REDEFINES may follow
      *> data-name-2 across them. The 85 golden pb2518_redefines_only_redefinitions_between covers the plain forms;
      *> the negative twins are conformance/negative/pb2518-redefines-past-intervening-storage and ...-roots.
      *>
      *> DERIVATION. V is two characters "ab"; the constant K and the type T (a one-character field) come between it
      *> and its redefinition VR (13.18.44.4 GR1: the same storage from the first character of V).
      *> L1: VR reads V: ab. L2: MOVE "yz" TO VR is seen through V: yz. L3: an item TYPEd as T is its own storage,
      *> one character: Q.
      *> L4: a LEGAL redefinition inside a type declaration (TB over TA, the declaration walked since the same change
      *> screens redefiners inside a TYPEDEF) still binds in its clone: TA is "mn" (13.18.57.4 GR1: the TYPE clause is
      *> "as though the data description identified by type-name-1 had been coded in" the entry, cite.py --check OK),
      *> TB is its first character: m.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2518TD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC XX VALUE "ab".
       01 K CONSTANT AS 5.
       01 T TYPEDEF.
          05 TF PIC X.
       01 VR REDEFINES V PIC XX.
       01 TQ TYPE T.
       01 T2 TYPEDEF.
          05 TA PIC XX VALUE "mn".
          05 TB REDEFINES TA PIC X.
       01 TQ2 TYPE T2.
       PROCEDURE DIVISION.
           DISPLAY "L1=" VR
           MOVE "yz" TO VR
           DISPLAY "L2=" V
           MOVE "Q" TO TF OF TQ
           DISPLAY "L3=" TF OF TQ
           DISPLAY "L4=" TB OF TQ2
           GOBACK.
END PROGRAM PB2518TD.
*>--- test
*> id: message-tag-refused-redefines-subject
*> rules: [SR-13.18.44.3-12]
*> portable: unverified
*>---
      *> kb/Work PB4740 - a message tag (USAGE MESSAGE-TAG, ISO 13.18.60.4 GR9: class and category message-tag) in a position its rules refuse.
      *> ISO 13.18.44.3 SR12: "The REDEFINES clause shall not be specified for a data item of class object,
      *> message-tag, or pointer or a strongly-typed group item." (cite.py --check 13.18.44.3 OK, SR 12.)
      *> The subject of the REDEFINES entry is a message tag.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDREDEFINESSUBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U PIC X(8).
       01 T REDEFINES U USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CONTINUE
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDREDEFINESSUBJ.
*>--- test
*> id: pb2071-template-pointer-redefines
*> rules: [SR-13.18.44.3-12]
*> portable: unverified
*>---
      *> kb/Work PB2071 - an UNUSED TYPEDEF template. ISO 13.18.44.3 SR12 (cite.py OK): "The REDEFINES clause shall not
      *> be specified for a data item of class object, message-tag, or pointer or a strongly-typed group item." P, the
      *> subject, is of class pointer. No TYPE clause references the template, which has no storage (ISO 13.18.58.4 GR2,
      *> cite.py OK), but a syntax rule binds the source as written (ISO 4.3), so the template is non-conforming. Before
      *> kb/Work PB2071 ResolveRedefines walked the storage forest only, so this compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W37BPB2071SR12.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U IS TYPEDEF STRONG.
          05 X PIC X(8).
          05 P REDEFINES X USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "P10".
           STOP RUN.
*>--- test
*> id: pb1280-redefines-constant-record
*> rules: [SR-13.18.44.3-13]
*> portable: unverified
*>---
      *> kb/Work PB1280 - SR13 - a CONSTANT RECORD redefined, then modified through the redefining name.
      *>   cite.py --check 13.18.44.3 "The data description entry for data-name-2 shall not contain the CONSTANT RECORD clause" -> OK
      *> COBOL2739 (redefines-entry-rule; SR8 is COBOL1539, SR10 COBOL1654). The positive twin is
      *> conformance/2002/pb1280_redefines_entry_rules_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1280N6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A CONSTANT RECORD.
          05 X PIC X(4) VALUE "ABCD".
       01 B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: message-tag-refused-redefines-target
*> rules: [SR-13.18.44.3-14]
*> portable: unverified
*>---
      *> kb/Work PB4740 - a message tag (USAGE MESSAGE-TAG, ISO 13.18.60.4 GR9: class and category message-tag) in a position its rules refuse.
      *> ISO 13.18.44.3 SR14: "Data-name-2 shall not be of class object, message-tag, or pointer, a strongly-typed
      *> group item, or an item subordinate to a strongly-typed group item." (cite.py --check 13.18.44.3 OK, SR
      *> 14.)
      *> The item redefined (data-name-2) is a message tag.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDREDEFINESTARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 U REDEFINES T PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           CONTINUE
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDREDEFINESTARG.
*>--- test
*> id: pb1282-redefines-in-strong-typedef
*> rules: [SR-13.18.44.3-14]
*> portable: unverified
*>---
      *> kb/Work PB1282. ISO 13.18.44.3 SR14: "Data-name-2 shall not be of class object, message-tag, or pointer, a
      *> strongly-typed group item, or an item subordinate to a strongly-typed group item." 13.18.58.4 GR3: "All other
      *> data description clauses and subordinate data descriptions are assumed by data defined using the type-name."
      *> So the REDEFINES written inside the STRONG template STRT is assumed by S1, a strongly-typed group item (ISO
      *> 8.5.3.1: described with a TYPE clause that references a STRONG type declaration), and its data-name-2 SA is an item
      *> subordinate to that strongly-typed group item: refused COBOL1697. 13.18.57.3 SR2 forbids a written
      *> subordinate entry under a TYPE entry, so the template is the only place the clause could be written at all;
      *> the earlier golden pb183_redefines_in_strong_typedef_ok answered 13.18.57.3 SR4 (the TYPE entry's own
      *> subject), a different rule, and pinned the acceptance this negative replaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1282N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 STRT IS TYPEDEF STRONG.
          05 SA PIC X(4) VALUE "abcd".
          05 SB REDEFINES SA PIC X(2).
       01 S1 TYPE STRT.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SA=" SA IN S1 " SB=" SB IN S1.
           STOP RUN.
