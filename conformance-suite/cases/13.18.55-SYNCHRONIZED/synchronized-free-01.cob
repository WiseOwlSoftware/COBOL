*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb539_sync_group_as_if_leaves
*> rules: [GR-13.18.55.4-1, GR-8.5.3.1-1]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB539 - a SYNCHRONIZED clause written on a group is the clause of each subordinate elementary item.
      *> 13.18.55.4 GR1: "When this clause is specified for a group item, it is treated as though it had instead been
      *>   separately specified for each of the subordinate elementary items for which this clause is permitted."
      *>   cite.py: OK  13.18.55.4 1)  (General rules)
      *> 8.5.3.1: "Each pair of corresponding elementary items shall have the same ALIGNED, BLANK WHEN ZERO, DYNAMIC
      *>   LENGTH, JUSTIFIED, PICTURE, SIGN, SYNCHRONIZED, and USAGE clauses"   cite.py: OK  8.5.3.1
      *> 14.8.2.2 2): "If either the formal parameter or the corresponding argument is a strongly-typed group item,
      *>   both shall be of the same type"   cite.py: OK  14.8.2.2 2)
      *> SYNCHRONIZED on a group item is a COBOL-2023 introduction (Annex E.3.2 item 6), so this is the 2023 witness.
      *> The prototype P539S declares TC with the clause on the GROUP; the caller declares TC with it on EACH LEAF,
      *> and the second pair does the same with SYNC LEFT. By GR1 each pair of declarations has the same SYNCHRONIZED
      *> clause on every pair of corresponding elementary items, so they are equivalent and both CALLs are legal
      *> (before the fix both were refused COBOL1688). P539S stores 42 into B1 and 7 into B2.
      *> G539 pins "for which this clause is permitted": a group-level VALUE forbids the clause on its subordinates
      *> (13.18.63.3 SR14, cite.py: OK  13.18.63.3 14)), so the group's clause reaches neither leaf and the entry is
      *> legal; its value is the literal "AB".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P539S IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  TC TYPEDEF STRONG SYNC.
           05  X1   PIC X.
           05  B1   PIC S9(4) COMP.
       01  TD TYPEDEF STRONG SYNC LEFT.
           05  X2   PIC X.
           05  B2   PIC S9(4) COMP.
       01  L TYPE TC.
       01  M TYPE TD.
       PROCEDURE DIVISION USING L M.
       END PROGRAM P539S.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P539.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P539S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  X1   PIC X SYNC.
           05  B1   PIC S9(4) COMP SYNC.
       01  TD TYPEDEF STRONG.
           05  X2   PIC X SYNC LEFT.
           05  B2   PIC S9(4) COMP SYNC LEFT.
       01  A TYPE TC.
       01  B TYPE TD.
       01  G539 SYNC VALUE "AB".
           05  GA   PIC X.
           05  GB   PIC X.
       PROCEDURE DIVISION.
           CALL P539S USING A B.
           DISPLAY "B1=" B1 OF A " B2=" B2 OF B.
           DISPLAY "G539=" G539.
           STOP RUN.
       END PROGRAM P539.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P539S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TC TYPEDEF STRONG SYNC.
           05  X1   PIC X.
           05  B1   PIC S9(4) COMP.
       01  TD TYPEDEF STRONG SYNC LEFT.
           05  X2   PIC X.
           05  B2   PIC S9(4) COMP.
       LINKAGE SECTION.
       01  L TYPE TC.
       01  M TYPE TD.
       PROCEDURE DIVISION USING L M.
           MOVE 42 TO B1 OF L.
           MOVE 7 TO B2 OF M.
           GOBACK.
       END PROGRAM P539S.
*>--- test
*> id: l1_sync_file_record
*> rules: [GR-13.18.55.4-11]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> ISO §2023:13.18.55.4 GR11 — the implementor's rules for synchronizing the
      *> RECORDS OF A FILE, as that affects the synchronization of elementary
      *> items. WiseOwl COBOL's stated rule is that there are none: a file record
      *> is laid out exactly as the equivalent WORKING-STORAGE group.
      *>
      *> THE RULE. §2023:13.18.55.4 GR11: "Any rules for synchronization of the
      *> records of a file, as this affects the synchronization of elementary
      *> items, shall be specified by the implementor."
      *> This is the FILE-level companion to GR9 a), which covers "the format
      *> on the external media of records or groups containing elementary
      *> items whose data description contains the SYNCHRONIZED clause".
      *> GR11 asks the separate question: do records of a FILE follow a
      *> different synchronization law from data in WORKING-STORAGE?
      *>
      *> THE DETERMINATION, docs/CONFORMANCE.md DOC-A.1-195: "GR11 adds no
      *> file-level synchronization", under the same item-195 determination
      *> that WiseOwl COBOL performs NO physical alignment for SYNCHRONIZED and
      *> generates NO implicit FILLER for it, and that "the external-media
      *> format of a record or group containing a SYNCHRONIZED elementary item
      *> is byte-identical to the same record written without the clause".
      *> Annex A.1 item 196 makes documenting the file-record rules optional;
      *> the determination is stated inside the item-195 row.
      *>
      *> THE LEGS.
      *> RECLEN-S / RECLEN-P — the two FD record descriptions differ ONLY in
      *>   the SYNCHRONIZED clause on their middle item, and both answer 4.
      *>   Each is measured while its own file is OPEN, so neither reads a
      *>   record area of a closed file.
      *>   Derived: PIC X + PIC S9(4) COMP + PIC X = 1 + 2 + 1, from
      *>   DOC-A.1-209 (USAGE DISPLAY is one byte per character position) and
      *>   DOC-A.1-205 (a 3-4 digit COMP item is 2 bytes). This is the same
      *>   number the equivalent WORKING-STORAGE group gives — the AUTO leg of
      *>   conformance:cases/8.5.1.6.4-Item-alignment-for-increased-object-code/l1_sync_occurs_and_no_auto_align measures exactly
      *>   that shape outside a file — so a file-level rule that padded RS-N
      *>   to a natural boundary would answer 5 or 6 here and split the two
      *>   sections apart.
      *> XREAD — the DECISIVE leg, and the one a length cannot fake. FS and FP
      *>   name the SAME external file. The record written through FS carries
      *>   the SYNCHRONIZED clause; the record read back through FP does NOT.
      *>   If a file-level synchronization rule inserted or moved bytes for
      *>   the synchronized description, the unsynchronized description would
      *>   decode the SAME bytes into different fields and at least one of the
      *>   three comparisons would fail. YES therefore says the two record
      *>   layouts are byte-for-byte the same on the external medium.
      *>   -1234 is used rather than a small value because its two's-
      *>   complement image is X"FB2E" (DOC-A.1-205: two's complement, most
      *>   significant byte first), two DIFFERENT non-printable bytes, so a
      *>   one-byte shift cannot survive the comparison by coincidence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SYN05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "l1syn05.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FP ASSIGN TO "l1syn05.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD FS.
       01 RS.
          05 RS-A PIC X.
          05 RS-N PIC S9(4) COMP SYNC.
          05 RS-Z PIC X.
       FD FP.
       01 RP.
          05 RP-A PIC X.
          05 RP-N PIC S9(4) COMP.
          05 RP-Z PIC X.
       WORKING-STORAGE SECTION.
       01 OKF PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FS
           DISPLAY "RECLEN-S=" FUNCTION BYTE-LENGTH(RS)
           MOVE "a" TO RS-A
           MOVE -1234 TO RS-N
           MOVE "z" TO RS-Z
           WRITE RS
           CLOSE FS
           MOVE "NO" TO OKF
           OPEN INPUT FP
           DISPLAY "RECLEN-P=" FUNCTION BYTE-LENGTH(RP)
           READ FP
               AT END CONTINUE
               NOT AT END
                   IF RP-A = "a" AND RP-N = -1234 AND RP-Z = "z"
                       MOVE "YES" TO OKF
                   END-IF
           END-READ
           CLOSE FP
           DISPLAY "XREAD=" OKF
           GOBACK.
END PROGRAM L1SYN05.
*>--- test
*> id: l1_sync_size_unchanged
*> rules: [GR-13.18.55.4-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:13.18.55.4 GR6 — any storage-position adjustment the
      *> SYNCHRONIZED clause causes does NOT change the SIZE of the
      *> synchronized item itself.
      *>
      *> THE RULE. §2023:13.18.55.4 GR6: "Any adjustment in storage position
      *> resulting from the SYNCHRONIZED clause does not affect the size of
      *> the synchronized data item."
      *> GR2 is what makes the rule non-trivial: it reserves the bytes
      *> "between the leftmost and rightmost natural boundaries delimiting
      *> this data item" and says "If the number of bytes required to store
      *> this data item is less than the number of bytes between those natural
      *> boundaries, the unused bytes or portions thereof shall not be used
      *> for any other data item" — and then GR2 a) and b) put those unused
      *> bytes in the size of the CONTAINING group and in a REDEFINES of it.
      *> GR6 is the boundary of that: the containing group may grow, the
      *> SYNCHRONIZED ITEM may not.
      *>
      *> WHAT THIS MEASURES, AND WHY IT IS NOT THE EXISTING WITNESS. The
      *> shipped golden conformance:cases/8.5.1.6.4-Item-alignment-for-increased-object-code/l1_byte_length_implicit_filler
      *> measures the GROUP's byte length around a synchronized item (its
      *> SYNC=3 leg, §2023:13.18.55.4 GR9b. GR6 is about the synchronized ITEM's
      *> own length, so every leg below applies FUNCTION BYTE-LENGTH
      *> (§2023:15.14.1, "an integer equal to the length of the argument in bytes")
      *> to the ELEMENTARY item, never to its group.
      *>
      *> THE SHAPE OF EACH LEG. Each pair is the same description twice, once
      *> with the clause and once without, and each is preceded inside its
      *> group by a one-byte item so that a natural-boundary adjustment WOULD
      *> be needed if the implementation performed one. GR6 requires the two
      *> numbers to agree; the no-clause twin is the reference GR6 names.
      *>
      *> THE ABSOLUTE NUMBERS, DERIVED.
      *> COMP  — docs/CONFORMANCE.md DOC-A.1-205 (the §2023:13.18.60.4 GR4
      *>         determination): a BINARY/COMP item of 3-4 digits occupies
      *>         2 bytes. So 2, with the clause and without it.
      *> SEP   — §2023:13.18.52.4 GR6a: with SEPARATE CHARACTER the operational
      *>         sign "is presumed to be the leading ... character position of
      *>         the data item ...; this character position is not a digit
      *>         position", so PIC S9(4) SIGN IS LEADING SEPARATE is 4 digit
      *>         positions plus one more character position = 5, at one byte
      *>         per character position (DOC-A.1-209). So 5 and 5 — the
      *>         separate sign position is not disturbed by the clause.
      *> ALNUM — DOC-A.1-209, one byte per character position: PIC X(3) is 3.
      *>         §2023:13.18.55.3 SR1 permits the clause on any elementary item, so
      *>         an alphanumeric carrier is in scope.
      *> LR    — GR4 ("SYNCHRONIZED LEFT ... will begin at the left byte of
      *>         the natural boundary") and GR5 ("SYNCHRONIZED RIGHT ... will
      *>         terminate on the right byte of the natural boundary") are the
      *>         two forms that name a boundary explicitly, and GR6 says
      *>         "ANY adjustment", so both must still answer 2.
      *>
      *> WHAT WOULD BREAK IT. An implementation that padded a synchronized
      *> item out to its natural boundary and counted the pad in the ITEM's
      *> length would answer COMP=4 2 or LR=4 4; one that placed a
      *> SYNCHRONIZED RIGHT item by left-padding it inside its own extent
      *> would answer LR=2 4. Both are printed differences.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SYN02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CB1.
          05 CB1A PIC X.
          05 CB1B PIC S9(4) COMP SYNC.
       01 CB2.
          05 CB2A PIC X.
          05 CB2B PIC S9(4) COMP.
       01 SD1.
          05 SD1A PIC X.
          05 SD1B PIC S9(4) SIGN IS LEADING SEPARATE SYNC.
       01 SD2.
          05 SD2A PIC X.
          05 SD2B PIC S9(4) SIGN IS LEADING SEPARATE.
       01 AN1.
          05 AN1A PIC X.
          05 AN1B PIC X(3) SYNC.
       01 AN2.
          05 AN2A PIC X.
          05 AN2B PIC X(3).
       01 LR1.
          05 LR1A PIC X.
          05 LR1B PIC S9(4) COMP SYNC LEFT.
          05 LR1C PIC X.
          05 LR1D PIC S9(4) COMP SYNC RIGHT.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "COMP=" FUNCTION BYTE-LENGTH(CB1B)
               " " FUNCTION BYTE-LENGTH(CB2B)
           DISPLAY "SEP=" FUNCTION BYTE-LENGTH(SD1B)
               " " FUNCTION BYTE-LENGTH(SD2B)
           DISPLAY "ALNUM=" FUNCTION BYTE-LENGTH(AN1B)
               " " FUNCTION BYTE-LENGTH(AN2B)
           DISPLAY "LR=" FUNCTION BYTE-LENGTH(LR1B)
               " " FUNCTION BYTE-LENGTH(LR1D)
           GOBACK.
END PROGRAM L1SYN02.
*>--- test
*> id: l1_sync_sign_position
*> rules: [GR-13.18.55.4-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:13.18.55.4 GR7 — with ANY form of the SYNCHRONIZED clause, the
      *> operational sign still appears in the position the SIGN clause
      *> specifies, explicitly or implicitly.
      *>
      *> THE RULE. §2023:13.18.55.4 GR7: "If the data description of an item
      *> contains an operational sign and any form of the SYNCHRONIZED clause,
      *> the sign of the item appears in the sign position explicitly or
      *> implicitly specified by the SIGN clause."
      *> "Any form" is GR3/GR4/GR5's three: bare SYNCHRONIZED, SYNCHRONIZED
      *> LEFT, SYNCHRONIZED RIGHT — all three name a natural boundary, and
      *> GR7 says none of them may move the sign off the position §2023:13.18.52
      *> put it on.
      *>
      *> THE EXPLICIT HALF, DERIVED FROM §2023:13.18.52.4 GR6 ALONE.
      *>   GR6 a) "The operational sign is presumed to be the leading (or,
      *>          respectively, trailing) character position of the data item
      *>          to which it applies; this character position is not a digit
      *>          position."
      *>   GR6 b) "The operational signs for positive and negative are the
      *>          basic special characters '+' and '-', respectively." (The
      *>          printed standard sets that second character as an en dash;
      *>          the basic special character it names is Table 1's "minus
      *>          sign (hyphen)", §2023:8.1.3.1 — U+002D HYPHEN-MINUS.)
      *> So PIC S9(4) SIGN IS ... SEPARATE is 5 character positions, at one
      *> byte each (docs/CONFORMANCE.md DOC-A.1-209), and VALUE -42 gives the
      *> digit string "0042":
      *>   P1V  LEADING SEPARATE  SYNC        -42 -> [-0042]
      *>   P2V  TRAILING SEPARATE SYNC        -42 -> [0042-]
      *>   P3V  LEADING SEPARATE  SYNC LEFT   +42 -> [+0042]
      *>   P4V  TRAILING SEPARATE SYNC RIGHT  +42 -> [0042+]
      *> Nothing here depends on an implementor determination: the SEPARATE
      *> form's position AND representation are both spec-defined.
      *> CTRL is the same description as P1V without the clause; GR7 makes the
      *> two images identical, so a SYNCHRONIZED form that shifted the sign
      *> would break CTRL even if it kept a self-consistent layout.
      *>
      *> THE IMPLICIT HALF — WHICH IS NOT THE NO-SIGN-CLAUSE CASE.
      *> §2023:13.18.52.4 GR4 removes that case from this rule's reach entirely:
      *> "A numeric item whose picture character-string contains the symbol
      *> 'S', and to which no SIGN clause applies ... The implementor shall
      *> specify the position and representation of the operational sign.
      *> General rules 5 and 6 do not apply to such signed numeric items."
      *> With no SIGN clause applying there is no "sign position ... specified
      *> by the SIGN clause" for GR7's consequent to name, so a bare
      *> PIC S9(4) SYNC with no SIGN clause anywhere would not exercise GR7 at
      *> all. The position a SIGN clause specifies IMPLICITLY is the one it
      *> applies by INHERITANCE from a containing group — §2023:13.18.52.4 GR1,
      *> "or for each numeric item subordinate to the group to which it
      *> applies" — and, secondarily, the position a written clause fixes
      *> WITHOUT the SEPARATE CHARACTER phrase (GR5 a) rather than with it.
      *> This golden takes both arms:
      *>   IMPL / IMPLEQ — I1V carries no SIGN clause of its own; the clause
      *>     sits on the containing group `01 I1 SIGN IS TRAILING SEPARATE`
      *>     (legal by §2023:13.18.52.3 SR1's third bullet, "an alphanumeric group
      *>     item"), and GR1 applies it to I1V. That inherited position is
      *>     fully spec-defined by GR6 a/b, so the image is printed
      *>     character-exact — [0042-] — and IMPLEQ pairs it against the
      *>     identical group I2 whose item carries no SYNC, which GR7
      *>     requires to agree.
      *>   EMBED — the written-but-not-SEPARATE arm: J1V PIC S9(4) SIGN IS
      *>     TRAILING SYNC against the identical J2V without SYNC. GR5 a)
      *>     fixes the POSITION ("associated with the leading (or,
      *>     respectively, trailing) digit position"), so the sign occupies an
      *>     EXISTING digit position and J1V is 4 bytes; but GR5 b) leaves
      *>     "what constitutes valid signs" to the implementor and
      *>     docs/CONFORMANCE.md has no DOC-A.1-178 row, so this arm asserts
      *>     only the EQUALITY GR7 actually claims and never prints either
      *>     image.
      *> IMPLEN pins the width the inherited arm rests on: I1V is 5 character
      *> positions by GR6 a) (the separate sign position "is not a digit
      *> position") at one byte each (DOC-A.1-209), so 01 I1 is 1 + 5 = 6 both
      *> with the SYNC clause and without it.
      *>
      *> Every image is read through a GROUP move to an alphanumeric item,
      *> which §2023:14.9.25.4 GR4 makes a byte transfer rather than a numeric
      *> conversion; the one-byte prefix in each group is what gives a
      *> boundary adjustment something to do, and the printed slice skips it.
      *> The prefixes of the compared groups carry a VALUE so that no
      *> undefined byte ever enters an equality.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SYN03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1.
          05 P1A PIC X.
          05 P1V PIC S9(4) SIGN IS LEADING SEPARATE SYNC VALUE -42.
       01 P2.
          05 P2A PIC X.
          05 P2V PIC S9(4) SIGN IS TRAILING SEPARATE SYNC
                  VALUE -42.
       01 P3.
          05 P3A PIC X.
          05 P3V PIC S9(4) SIGN IS LEADING SEPARATE SYNC LEFT
                  VALUE +42.
       01 P4.
          05 P4A PIC X.
          05 P4V PIC S9(4) SIGN IS TRAILING SEPARATE SYNC RIGHT
                  VALUE +42.
       01 P5.
          05 P5A PIC X.
          05 P5V PIC S9(4) SIGN IS LEADING SEPARATE VALUE -42.
       01 I1 SIGN IS TRAILING SEPARATE.
          05 I1A PIC X VALUE "p".
          05 I1V PIC S9(4) SYNC VALUE -42.
       01 I2 SIGN IS TRAILING SEPARATE.
          05 I2A PIC X VALUE "p".
          05 I2V PIC S9(4) VALUE -42.
       01 J1.
          05 J1A PIC X VALUE "p".
          05 J1V PIC S9(4) SIGN IS TRAILING SYNC VALUE -42.
       01 J2.
          05 J2A PIC X VALUE "p".
          05 J2V PIC S9(4) SIGN IS TRAILING VALUE -42.
       01 W1 PIC X(6).
       01 W2 PIC X(6).
       01 W3 PIC X(6).
       01 W4 PIC X(6).
       01 W5 PIC X(6).
       01 V1 PIC X(6).
       01 V2 PIC X(6).
       01 U1 PIC X(5).
       01 U2 PIC X(5).
       01 CFLAG PIC X(3).
       01 IFLAG PIC X(3).
       01 EFLAG PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           MOVE P1 TO W1
           MOVE P2 TO W2
           MOVE P3 TO W3
           MOVE P4 TO W4
           MOVE P5 TO W5
           DISPLAY "EXPL=[" W1(2:5) "][" W2(2:5) "][" W3(2:5)
               "][" W4(2:5) "]"
           MOVE "NO" TO CFLAG
           IF W1(2:5) = W5(2:5)
               MOVE "YES" TO CFLAG
           END-IF
           DISPLAY "CTRL=" CFLAG
           MOVE I1 TO V1
           MOVE I2 TO V2
           MOVE "NO" TO IFLAG
           IF V1 = V2
               MOVE "YES" TO IFLAG
           END-IF
           DISPLAY "IMPL=[" V1(2:5) "]"
           DISPLAY "IMPLEQ=" IFLAG
           MOVE J1 TO U1
           MOVE J2 TO U2
           MOVE "NO" TO EFLAG
           IF U1 = U2
               MOVE "YES" TO EFLAG
           END-IF
           DISPLAY "EMBED=" EFLAG
           DISPLAY "IMPLEN=" FUNCTION BYTE-LENGTH(I1)
               " " FUNCTION BYTE-LENGTH(I2)
           GOBACK.
END PROGRAM L1SYN03.
*>--- test
*> id: pb538-sync-left-right-differ
*> rules: [GR-8.5.3.1-1, GR-13.18.55.4-4, GR-13.18.55.4-5]
*> portable: unverified
*>---
      *> kb/Work PB538 - SYNC LEFT and SYNC RIGHT are two different SYNCHRONIZED clauses, so two declarations of one
      *> type-name that differ only in them are not equivalent.
      *> 8.5.3.1: "Each pair of corresponding elementary items shall have the same ALIGNED, BLANK WHEN ZERO, DYNAMIC
      *>   LENGTH, JUSTIFIED, PICTURE, SIGN, SYNCHRONIZED, and USAGE clauses"   cite.py: OK  8.5.3.1
      *> 13.18.55.4 GR4: "SYNCHRONIZED LEFT specifies that the elementary item is to be positioned such that it will
      *>   begin at the left byte of the natural boundary in which the elementary item is placed."
      *>   cite.py: OK  13.18.55.4 4)
      *> 13.18.55.4 GR5: "SYNCHRONIZED RIGHT specifies that the elementary item is to be positioned such that it will
      *>   terminate on the right byte of the natural boundary in which the elementary item is placed."
      *>   cite.py: OK  13.18.55.4 5)
      *> 14.8.2.2 2): "If either the formal parameter or the corresponding argument is a strongly-typed group item,
      *>   both shall be of the same type"   cite.py: OK  14.8.2.2 2)
      *> The prototype's B1 is SYNC LEFT and the caller's is SYNC RIGHT; everything else is the same. The two lay out
      *> identically under the one-byte natural boundary (docs/CONFORMANCE.md DOC-A.1-197), but the CLAUSES differ,
      *> so A is not of the same type as L and the CALL is refused COBOL1688 (before the fix the phrase was
      *> discarded at bind and the CALL compiled clean). The positive twin is 2023/pb539_sync_group_as_if_leaves.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P538S IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  X1   PIC X.
           05  B1   PIC S9(4) COMP SYNC LEFT.
       01  L TYPE TC.
       PROCEDURE DIVISION USING L.
       END PROGRAM P538S.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P538.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P538S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  X1   PIC X.
           05  B1   PIC S9(4) COMP SYNC RIGHT.
       01  A TYPE TC.
       PROCEDURE DIVISION.
           CALL P538S USING A.
           STOP RUN.
       END PROGRAM P538.
*>--- test
*> id: pb494-typedef-sync-group-below-2023
*> rules: [SR-13.18.55.3-1]
*> portable: unverified
*>---
      *> kb/Work PB494 - SYNCHRONIZED on a group item is a COBOL-2023 introduction (Annex E.3.2 item 6: "This clause
      *> may now be specified for a group level data item"), and a TYPE DECLARATION's group is a group item: the 2023
      *> text of 13.18.55.3 SR1, "The SYNCHRONIZED clause may be specified for group and elementary items"
      *> (cite.py: OK  13.18.55.3 1)), is what admits it. TYPEDEF is a COBOL-2002 clause, so the TYPEDEF arm is
      *> refused at 2002 and 2014 with COBOL0900, exactly as conformance:negative/sync_group_below_2023 refuses a
      *> storage group. Before the fix the gate ran only over the storage forest, which a type declaration is not
      *> part of, so this program compiled and ran at 2002 and 2014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P494T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TG TYPEDEF SYNC.
           05  A PIC S9(4) COMP.
           05  B PIC X.
       01  V TYPE TG.
       PROCEDURE DIVISION.
           MOVE 5 TO A OF V
           DISPLAY "A=" A OF V
           STOP RUN.
*>--- test
*> id: sync_group_below_2023
*> rules: [SR-13.18.55.3-1]
*> portable: unverified
*>---
      *> SYNCHRONIZED on a GROUP item (ISO Annex E.3.2 item 6 / VCR row 43) is a COBOL-2023 introduction; below
      *> 2023 it is refused with COBOL0900 (P3 step 10 — it was silently accepted). The refusal is a hard error
      *> under --permissive too (CA14, owner-approved option (a)): --permissive is the migration mode for constructs
      *> an edition REMOVED, and has no meaning for one the targeted edition has not yet acquired (kb/Work PB494; the
      *> TYPEDEF arm is conformance:negative/pb494-typedef-sync-group-below-2023).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G SYNCHRONIZED.
         05 A PIC X.
         05 B PIC X.
       PROCEDURE DIVISION.
       M. STOP RUN.
*>--- test
*> id: l1_sync_abbreviation
*> rules: [SR-13.18.55.3-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:13.18.55.3 SR2 — "SYNC is an abbreviation for SYNCHRONIZED."
      *> The abbreviation is accepted EVERYWHERE the full word is, in every
      *> form of the clause, and produces the identical layout.
      *>
      *> THE RULE. §2023:13.18.55.3 SR2: "SYNC is an abbreviation for
      *> SYNCHRONIZED." An abbreviation is not a second clause with similar
      *> behaviour — it is the SAME clause spelled shorter, so every place
      *> §2023:13.18.55 reaches has to answer identically to both spellings, and
      *> nowhere may accept one and refuse the other.
      *>
      *> WHERE THE CLAUSE CAN BE WRITTEN, and therefore what this golden has
      *> to pair.
      *>   §2023:13.18.55.3 SR1: "The SYNCHRONIZED clause may be specified for
      *>   group and elementary items." — so both an elementary entry and a
      *>   group entry, and a level-77 entry, which §2023:8.5.1.3.2 GR3 makes an
      *>   elementary item ("Entries that specify noncontiguous data items
      *>   that are not subdivisions of other items, and are not themselves
      *>   subdivided, have been assigned the special level-number 77").
      *>   §2023:13.18.55.2's general format offers the optional LEFT / RIGHT
      *>   phrase, governed by GR4 and GR5 — so all three forms (bare, LEFT,
      *>   RIGHT) are written in both spellings.
      *> Group SYNCHRONIZED is a COBOL-2023 introduction, which is why the
      *> GROUP leg lives in the 2023 corpus; the companion witness
      *> negative/l1_sync_abbrev_group_below_2023 proves the ABBREVIATION
      *> reaches that same edition gate below 2023, which is the half a
      *> positive golden cannot show.
      *>
      *> THE NUMBERS, AND WHY THEY ARE NOT ARBITRARY.
      *> The absolute answers come from the §2023:13.18.55.4 GR9 implementor
      *> determination, docs/CONFORMANCE.md DOC-A.1-195: WiseOwl COBOL performs
      *> NO physical alignment for SYNCHRONIZED and generates NO implicit
      *> FILLER for it. Combined with DOC-A.1-205 (a BINARY/COMP item of 3-4
      *> digits occupies 2 bytes) and DOC-A.1-209 (USAGE DISPLAY is one byte
      *> per character position):
      *>   a PIC S9(4) COMP elementary item is 2 bytes — the L77 leg;
      *>   PIC X + PIC S9(4) COMP + PIC X is 1 + 2 + 1 = 4 bytes — the ELEM,
      *>   LEFT, RIGHT and GROUP legs.
      *> SR2 itself is the EQUALITY of the two numbers on each line; the
      *> absolute value is what keeps the leg honest, since a pair that read
      *> "4 4" while the true answer was 3 would be two wrong answers in
      *> agreement.
      *>
      *> WHAT WOULD BREAK EACH LEG. If SYNC and SYNCHRONIZED were separate
      *> constructs, the failure would not be a different number — it would be
      *> a COMPILE error on whichever spelling one of the five positions did
      *> not accept, which is exactly what this golden's five position-pairs
      *> are for. The IMG leg then compares the two byte images directly:
      *> both groups hold "a", -1234 and "z", and §2023:14.9.25.4 GR4 makes the
      *> group move to an alphanumeric item a byte transfer, so X1 = X2 is a
      *> comparison of the stored bytes, not of the described values.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SYN01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 K1 PIC S9(4) COMP SYNC.
       77 K2 PIC S9(4) COMP SYNCHRONIZED.
       01 E1.
          05 E1A PIC X VALUE "a".
          05 E1B PIC S9(4) COMP SYNC VALUE -1234.
          05 E1C PIC X VALUE "z".
       01 E2.
          05 E2A PIC X VALUE "a".
          05 E2B PIC S9(4) COMP SYNCHRONIZED VALUE -1234.
          05 E2C PIC X VALUE "z".
       01 LF1.
          05 LF1A PIC X.
          05 LF1B PIC S9(4) COMP SYNC LEFT.
          05 LF1C PIC X.
       01 LF2.
          05 LF2A PIC X.
          05 LF2B PIC S9(4) COMP SYNCHRONIZED LEFT.
          05 LF2C PIC X.
       01 RT1.
          05 RT1A PIC X.
          05 RT1B PIC S9(4) COMP SYNC RIGHT.
          05 RT1C PIC X.
       01 RT2.
          05 RT2A PIC X.
          05 RT2B PIC S9(4) COMP SYNCHRONIZED RIGHT.
          05 RT2C PIC X.
       01 GRA SYNC.
          05 GRA-A PIC X.
          05 GRA-N PIC S9(4) COMP.
          05 GRA-Z PIC X.
       01 GRB SYNCHRONIZED.
          05 GRB-A PIC X.
          05 GRB-N PIC S9(4) COMP.
          05 GRB-Z PIC X.
       01 X1 PIC X(4).
       01 X2 PIC X(4).
       01 IMGF PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "L77=" FUNCTION BYTE-LENGTH(K1)
               " " FUNCTION BYTE-LENGTH(K2)
           DISPLAY "ELEM=" FUNCTION BYTE-LENGTH(E1)
               " " FUNCTION BYTE-LENGTH(E2)
           DISPLAY "LEFT=" FUNCTION BYTE-LENGTH(LF1)
               " " FUNCTION BYTE-LENGTH(LF2)
           DISPLAY "RIGHT=" FUNCTION BYTE-LENGTH(RT1)
               " " FUNCTION BYTE-LENGTH(RT2)
           DISPLAY "GROUP=" FUNCTION BYTE-LENGTH(GRA)
               " " FUNCTION BYTE-LENGTH(GRB)
           MOVE E1 TO X1
           MOVE E2 TO X2
           MOVE "NO" TO IMGF
           IF X1 = X2
               MOVE "YES" TO IMGF
           END-IF
           DISPLAY "IMG=" IMGF
           GOBACK.
END PROGRAM L1SYN01.
