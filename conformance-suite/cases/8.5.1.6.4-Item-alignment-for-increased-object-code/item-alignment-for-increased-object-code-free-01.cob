*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1_byte_length_implicit_filler
*> rules: [GR-8.5.1.6.4-1, GR-13.18.55.4-2, GR-13.18.55.4-3, GR-13.18.55.4-9, RV-15.14.4-3, FMT-13.18.55.2, DOC-A.1-12, DOC-A.1-195, DOC-A.1-197, GR-13.18.55.4-4, GR-13.18.55.4-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:15.14.4 RV3 FUNCTION BYTE-LENGTH - "The returned value shall include the number of implicit filler
      *> positions, if any, in argument-1" (plus the r4 LEVEL-77 legs, where the standard says filler is NOT
      *> generated and the rounding is therefore the whole answer).
      *>
      *> WHERE IMPLICIT FILLER COMES FROM. §2023:8.5.1.6.3 "Alignment of data items of usage bit" names three sources:
      *>  (a) "Following a bit data item within an alphanumeric group item, within a strongly-typed group item,
      *>      or within a bit group item, as needed to advance alignment to a required natural boundary for the
      *>      next item within that group";
      *>  (b) "Following a bit data item that is the last data item in a record that is an alphanumeric group or
      *>      strongly-typed group item, as needed to increase the number of bits to fill an integral number of
      *>      characters" - §2023:13.18.29.4 GR3: "If a GROUP-USAGE clause is not specified or implied for a group
      *>      item that is not strongly typed and is not a variable-length group, that group item is an
      *>      alphanumeric group item", so this reaches every group below;
      *>  (c) "As defined by the implementor for a bit data item described with the SYNCHRONIZED clause."
      *>
      *> WHICH OF THE THREE A BYTE COUNT CAN SEE - and this golden claims only what it measures.
      *> SOURCE (a) IS DISCRIMINATING and is what the RUN2 / TRAIL / NEST legs are built on: each is sized so that
      *> dropping the interior run CHANGES the answer (RUN2 4 vs 3, TRAIL 3 vs 2, NEST 3/4 vs 2/3). One short run
      *> would be absorbed by r4's ceiling, which is why no leg here carries only one.
      *> SOURCE (b) IS UNOBSERVABLE THROUGH EITHER LENGTH FUNCTION, BY CONSTRUCTION - and this golden says so
      *> instead of claiming a leg for it. All source (b) ever does is complete a PARTIAL TRAILING byte ("as
      *> needed to increase the number of bits to fill an integral number of characters"), and BOTH length rules
      *> round a partial position up regardless: §2023:15.14.4 RV4 - "When argument-1 does not occupy an integral number
      *> of bytes, the returned value is rounded to the next larger integer value" - and §2023:15.50.4 RV9 - "When the
      *> returned value is expressed as a number of alphanumeric character positions and argument-1 does not
      *> occupy an integral number of positions, the returned value is rounded to the next larger integer value".
      *> Every shape source (b) can reach returns ALPHANUMERIC character positions (§2023:15.50.4 RV3; r1's boolean
      *> positions and r2's national positions belong to the shapes §2023:8.5.1.6.3's NOTE excludes from trailing
      *> filler), so the ceiling absorbs it in both functions. Here: TRAIL is 3 with the trailing run and 3
      *> without it (19 bits), ADJ3 is 2 either way (9 bits), NEST is 3 and 4 either way (17 and 25 bits).
      *> ⛔ AND THE SAME HOLDS FOR THE FUNCTION LENGTH GOLDEN OFTEN CREDITED WITH IT. The MIX=4 leg of
      *> conformance:cases/13.18.60-USAGE/pb43_usage_bit_occupies_bits does NOT discriminate source (b) either - W-MIX is 3 bytes
      *> plus 5 bits, which is 4 character positions with the trailing filler and 4 without it, because r9 rounds.
      *> §2023:15.50.4 RV5 ("The returned length shall include the number of implicit FILLER positions, if any, in
      *> argument-1") is SATISFIED by that leg, not WITNESSED by it - a distinction worth writing down, because
      *> the opposite claim is what this golden inherited before the derivation was re-run against r9.
      *> SOURCE (c) IS EXERCISED, AT ZERO, AND THE LEG DISCRIMINATES (SBIT). It reaches "a bit data item
      *> described with the SYNCHRONIZED clause", and there §2023:8.5.1.6.3 hands the implementor BOTH the amount and
      *> the placement - "The implementor defines the positioning rules associated with any filler bit positions"
      *> - because the clause's own ordinary placement rules exclude that shape by their words: "Alignment of
      *> elementary bit data items and bit group items within a record, when neither a SYNCHRONIZED clause nor an
      *> ALIGNED clause is specified, is at the next bit position in storage", and the paragraph below it reaches
      *> only "all other bit data items within a record, when a SYNCHRONIZED clause is not specified".
      *> §2023:13.18.55.4 GR10 withholds even the AUTOMATIC form from the shape - "An implementor may optionally
      *> specify automatic alignment for any internal data representations except for bit data items and, within
      *> a record, data items described with usage display or national" - so nothing but the implementor's own
      *> determination decides it. WiseOwl COBOL's is ZERO filler bit positions, the bit item sitting exactly where
      *> the same item without the clause would (Annex A.1 item 195; CONFORMANCE.md §7 item 195).
      *> SO THIS GOLDEN CLOSES §2023:15.14.4 RV3 ON SOURCES (a) AND (c), and states why (b) is not closable here.
      *> BITS PER BYTE. §2023:8.1.2: "The implementor shall specify the number of bits in a byte for each supported
      *> computer." WiseOwl COBOL pins 8 (CONFORMANCE.md DOC-A.1-12; Annex A.1 item 12, "Byte (number of bits in) …
      *> (8.1.2, Computer's coded character set)" — item 209 is USAGE DISPLAY, and this comment inherited that
      *> number from the misfiled §7 row repaired 2026-09-03), which is what turns every bit
      *> count below into its byte answer.
      *>
      *> RUN2  - two INTERIOR filler runs, source (a). Placement is §2023:8.5.1.6.3's second paragraph: a bit item
      *>         whose predecessor is NOT a bit item of the same level falls under "Alignment of all other bit
      *>         data items within a record, when a SYNCHRONIZED clause is not specified, is at the first bit
      *>         position of the first available byte", and the bits skipped to reach the next item's natural
      *>         boundary ARE the filler.
      *>         R2B1 bit 1 | filler 7 | R2A1 bits 9-16 | R2B2 bit 17 | filler 7 | R2A2 bits 25-32.
      *>         data 1+8+1+8 = 18 bits, filler 7+7 = 14, r3 total 32 bits = 4 bytes. Drop source (a) and the
      *>         answer is ceil(18/8) = 3, so 4 is the value only r3 produces.
      *> TRAIL - one interior source-(a) run, across a character item.
      *>         TRB1 bits 1-3 | filler 5 | TRA1 bits 9-16 | TRB2 bits 17-19 | trailing filler 5 = 24 bits = 3.
      *>         Without the source-(a) run the data is 3+8+3 = 14 bits -> ceil(14/8) = 2.
      *> NEST  - the same source ONE LEVEL DEEPER (05/10), and the enclosing group over the result.
      *>         NSI: NSB1 bit 1 | filler 7 | NSA2 bits 9-16 | NSB2 bit 17 | trailing filler 7 = 24 bits = 3.
      *>         NSG: NSA bits 1-8, then NSI (an alphanumeric group, not a bit item, so it starts at the next
      *>         available byte) 24 bits = 32 bits = 4. Without the source-(a) run: 10 and 18 bits -> 2 and 3.
      *> ADJ3  - THREE ADJACENT same-level bit siblings summing to 9 bits, i.e. one run crossing a byte boundary.
      *>         §2023:8.5.1.6.3's first bullet puts "an elementary bit data item immediately following an elementary
      *>         bit data item or bit group item of the same level" at the NEXT BIT POSITION, so the three SHARE
      *>         bits 1-9 and the answer is 2; an implementation giving each sibling its own byte answers 3. This
      *>         leg pins the SHARING rule - the placement r3's count is taken over - not a filler source.
      *> SYNC  - the OTHER implicit-filler law, and it is NOT §2023:8.5.1.6.3's. SYN is a binary NUMERIC item, not a
      *>         bit data item, so §2023:8.5.1.6.3 source (c) does not reach it; the clause that governs it is
      *>         §2023:13.18.55.4 GR9b - "Any necessary generation of implicit FILLER, if the elementary item
      *>         immediately preceding an item containing the SYNCHRONIZED clause does not terminate at an
      *>         appropriate natural boundary" - under GR9's "The effect of this clause is defined by the
      *>         implementor". That obligation is Annex A.1 item 195, and WiseOwl COBOL's determination is NO
      *>         physical alignment and NO generated FILLER (CONFORMANCE.md §7 item 195). A COMP 9(4) item is
      *>         2 bytes (item 205: 3-4 digits -> 2), so the group is 1 + 2 = 3. An implementation aligning SYN
      *>         to a 2-byte boundary would answer 4, so the leg measures the determination rather than assuming it.
      *> SBIT  - §2023:8.5.1.6.3 SOURCE (c), the one shape that clause hands to the implementor: a BIT data item
      *>         carrying the SYNCHRONIZED clause. §2023:13.18.55.3 SR1 makes the source legal - "The SYNCHRONIZED
      *>         clause may be specified for group and elementary items" - and no syntax rule excludes a bit item.
      *>         SBB1 and SBB2 are two 3-bit siblings of the SAME level and only SBB2 carries the clause. Under
      *>         the item-195 determination SBB2 sits where an unSYNCHRONIZED sibling would - the shared next bit
      *>         position - so the group is 3+3 = 6 bits, trailing filler 2, = 8 bits = 1 byte. An implementation
      *>         that generated source-(c) filler to byte-align SBB2 answers 8+3 = 11 bits = 2. The leg therefore
      *>         MEASURES the determination instead of restating it, and ADJ3 above is its clause-free control
      *>         (the same sharing, 9 bits, no SYNCHRONIZED anywhere).
      *> L77   - §2023:15.14.4 RV4, on the ONE shape §2023:8.5.1.6.3's NOTE excludes from filler entirely: "No filler is
      *>         generated at the end of a record that is entirely a bit group, at the end of a level 77 item,
      *>         or at the end of a level 1 elementary item." A level-77 PIC 1(12) USAGE BIT therefore occupies
      *>         exactly 12 bits - one and a half bytes - and r4 applies: "When argument-1 does not occupy an
      *>         integral number of bytes, the returned value is rounded to the next larger integer value" -> 2.
      *>         L77I is the CONTROL where r4 must NOT fire: 8 bits is an integral byte, so 1, not 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1BLFILL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 L77B PIC 1(12) USAGE BIT.
       77 L77I PIC 1(8) USAGE BIT.
       01 R2G.
          05 R2B1 PIC 1 USAGE BIT.
          05 R2A1 PIC X(1).
          05 R2B2 PIC 1 USAGE BIT.
          05 R2A2 PIC X(1).
       01 TRG.
          05 TRB1 PIC 1(3) USAGE BIT.
          05 TRA1 PIC X(1).
          05 TRB2 PIC 1(3) USAGE BIT.
       01 NSG.
          05 NSA PIC X(1).
          05 NSI.
             10 NSB1 PIC 1 USAGE BIT.
             10 NSA2 PIC X(1).
             10 NSB2 PIC 1 USAGE BIT.
       01 A3G.
          05 A3B1 PIC 1(3) USAGE BIT.
          05 A3B2 PIC 1(3) USAGE BIT.
          05 A3B3 PIC 1(3) USAGE BIT.
       01 SYG.
          05 SYA PIC X(1).
          05 SYN PIC 9(4) COMP SYNCHRONIZED.
       01 SBG.
          05 SBB1 PIC 1(3) USAGE BIT.
          05 SBB2 PIC 1(3) USAGE BIT SYNCHRONIZED.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "RUN2=" FUNCTION BYTE-LENGTH(R2G).
           DISPLAY "TRAIL=" FUNCTION BYTE-LENGTH(TRG).
           DISPLAY "NEST=" FUNCTION BYTE-LENGTH(NSI) " " FUNCTION BYTE-LENGTH(NSG).
           DISPLAY "ADJ3=" FUNCTION BYTE-LENGTH(A3G).
           DISPLAY "SYNC=" FUNCTION BYTE-LENGTH(SYG).
           DISPLAY "SBIT=" FUNCTION BYTE-LENGTH(SBG).
           DISPLAY "L77=" FUNCTION BYTE-LENGTH(L77B) " " FUNCTION BYTE-LENGTH(L77I).
           GOBACK.
END PROGRAM L1BLFILL.
*>--- test
*> id: l1_sync_occurs_and_no_auto_align
*> rules: [GR-8.5.1.6.4-1, GR-8.5.1.6.4-2, GR-13.18.55.4-8, GR-13.18.55.4-10]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:13.18.55.4 GR8 + GR10 — the SYNCHRONIZED clause inside a table
      *> applies to EVERY occurrence (and its implicit FILLER is generated per
      *> occurrence), and the OPTIONAL automatic alignment GR10 offers is not
      *> specified by this implementor, so nothing is aligned without the
      *> clause either.
      *>
      *> THE RULES.
      *> §2023:13.18.55.4 GR8: "When the SYNCHRONIZED clause is specified in the
      *> data description entry that contains an OCCURS clause, or in the data
      *> description entry of a data item subordinate to the data description
      *> entry that contains an OCCURS clause, then: a) The SYNCHRONIZED
      *> clause applies to each occurrence of the data item. b) Any implicit
      *> FILLER generated for other data items within that same table is
      *> generated for each occurrence of those data items (see General rule
      *> 9b)."
      *> §2023:13.18.55.4 GR10: "An implementor may optionally specify automatic
      *> alignment for any internal data representations except for bit data
      *> items and, within a record, data items described with usage display
      *> or national. A record itself may be automatically synchronized."
      *>
      *> THE DETERMINATION THESE TWO REST ON, docs/CONFORMANCE.md DOC-A.1-195
      *> (the §2023:13.18.55.4 GR9 obligation, Annex A.1 item 195): WiseOwl COBOL
      *> performs NO physical alignment for SYNCHRONIZED and generates NO
      *> implicit FILLER for it — and "GR10's optional automatic alignment is
      *> not specified, so nothing is aligned without the clause either", and
      *> "GR8 b)'s per-occurrence FILLER is vacuous inside a table". Annex A.1
      *> item 7 makes GR10's documentation obligation optional ("This item is
      *> optional. This item, if provided by the implementor, shall be
      *> documented"), and declining the option is a conforming choice — so
      *> what a golden owes here is the DOCUMENTED choice measured, not a
      *> layout invented to match the code.
      *>
      *> ⚠ WHAT GR8 a) CAN AND CANNOT DISCRIMINATE, SAID PLAINLY. With zero
      *> filler generated anywhere, an occurrence carrying the clause is laid
      *> out exactly like one that does not, so applying GR8 a) to every
      *> occurrence and applying it to none are the same program. This golden
      *> does NOT claim to separate a) from a vacuous a). What it does
      *> separate is the SHAPE: an implementation that aligned the binary leaf
      *> and applied that per occurrence answers SUBORD=12, and one that
      *> applied it to the first occurrence only answers SUBORD=10. The
      *> vacuity itself is earned elsewhere, by the SYNC=3 leg of the shipped
      *> conformance:cases/8.5.1.6.4-Item-alignment-for-increased-object-code/l1_byte_length_implicit_filler, which rules out a
      *> 2-byte alignment for exactly this carrier.
      *>
      *> THE NUMBERS.
      *> SUBORD — GR8's SECOND entry point, the clause on an item SUBORDINATE
      *>   to the OCCURS entry. One occurrence is PIC X + PIC S9(4) COMP =
      *>   1 + 2 (DOC-A.1-209 one byte per character position; DOC-A.1-205 a
      *>   3-4 digit COMP item is 2 bytes) = 3, and three occurrences are 9.
      *>   The second number is the clause-free twin, which GR8 read against
      *>   the item-195 determination requires to agree.
      *> ONOCCURS — GR8's FIRST entry point, the clause written IN the entry
      *>   that carries the OCCURS clause. One byte of prefix plus three
      *>   2-byte COMP occurrences = 1 + 6 = 7, and again its clause-free
      *>   twin. THE ONE-BYTE PREFIX IS WHAT MAKES THIS LEG ABLE TO FAIL —
      *>   without it the occurrences sit on even offsets already (0, 2, 4),
      *>   so an implementation that aligned every occurrence would answer 6
      *>   too and the leg would measure nothing; with the prefix, a 2-byte
      *>   per-occurrence alignment answers 8.
      *> ONE — one occurrence's shape declared OUTSIDE any table: 3. Together
      *>   with SUBORD=9 this is 3 x 3, i.e. the per-occurrence extent inside
      *>   the table is exactly the extent outside it — the arithmetic GR8 b)
      *>   would break if a per-occurrence FILLER were generated.
      *> AUTO — GR10's FIRST sentence, with NO SYNCHRONIZED clause anywhere in
      *>   the group: 1 + 2 + 1 = 4. An implementor who had elected automatic
      *>   alignment for binary would answer 5 or 6 (a pad before the COMP
      *>   item, and a trailing pad if the record were rounded too).
      *> AUTO8 — the same question on the widest carrier, USAGE BINARY-DOUBLE,
      *>   8 bytes (DOC-A.1-207): 1 + 8 + 1 = 10. This is the leg an
      *>   8-byte-boundary alignment policy would answer 17 or 24 on, so it is
      *>   where an automatic-alignment election would be hardest to hide.
      *> REC — GR10's SECOND sentence, "A record itself may be automatically
      *>   synchronized", is NOT observable through a length function, and
      *>   THIS LEG MAKES NO CLAIM ABOUT IT. Automatic synchronization of a
      *>   record is a PLACEMENT (the record begins on a natural boundary),
      *>   and GR6 — "Any adjustment in storage position resulting from the
      *>   SYNCHRONIZED clause does not affect the size of the synchronized
      *>   data item" — keeps the size constant under any such adjustment, so
      *>   an implementor who HAD elected record synchronization would still
      *>   report 3. What REC=3 does exclude is the one shape of that election
      *>   a length CAN see: a policy that padded a record out to a natural
      *>   boundary would answer 4 or 8. Where a record-level rule would
      *>   really show is the file-record legs of
      *>   conformance:cases/13.18.55-SYNCHRONIZED/l1_sync_file_record, which answer 4/4 with no
      *>   padding.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SYN04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1.
          05 T1E OCCURS 3 TIMES.
             10 T1A PIC X.
             10 T1B PIC S9(4) COMP SYNC.
       01 T2.
          05 T2E OCCURS 3 TIMES.
             10 T2A PIC X.
             10 T2B PIC S9(4) COMP.
       01 T3.
          05 T3P PIC X.
          05 T3E PIC S9(4) COMP SYNC OCCURS 3 TIMES.
       01 T4.
          05 T4P PIC X.
          05 T4E PIC S9(4) COMP OCCURS 3 TIMES.
       01 N1.
          05 N1A PIC X.
          05 N1B PIC S9(4) COMP SYNC.
       01 A1.
          05 A1A PIC X.
          05 A1B PIC S9(4) COMP.
          05 A1C PIC X.
       01 A2.
          05 A2A PIC X.
          05 A2B USAGE BINARY-DOUBLE SIGNED.
          05 A2C PIC X.
       01 A3.
          05 A3A PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SUBORD=" FUNCTION BYTE-LENGTH(T1)
               " " FUNCTION BYTE-LENGTH(T2)
           DISPLAY "ONOCCURS=" FUNCTION BYTE-LENGTH(T3)
               " " FUNCTION BYTE-LENGTH(T4)
           DISPLAY "ONE=" FUNCTION BYTE-LENGTH(N1)
           DISPLAY "AUTO=" FUNCTION BYTE-LENGTH(A1)
           DISPLAY "AUTO8=" FUNCTION BYTE-LENGTH(A2)
           DISPLAY "REC=" FUNCTION BYTE-LENGTH(A3)
           GOBACK.
END PROGRAM L1SYN04.
