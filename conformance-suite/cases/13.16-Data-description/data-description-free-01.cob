*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb2533-data-entry-reserved-word-clause
*> rules: [FMT-13.16.2]
*> portable: unverified
*>---
      *> kb/Work PB2533 - a RESERVED word written among the clauses of the CLOSED ISO 13.16.2 Format 1
      *> general format ("level-number [ entry-name-clause ] ..."; cite.py --check 13.16.2 "level-number"
      *> -> OK, General formats) is refused BY NAME, as an ordinary word run is (pb487-unrecognized-data-clause).
      *> BLOCK opens the BLOCK CONTAINS clause of a FILE description entry (13.4.5.2), not of a data
      *> description entry.  It was refused with a bare parse error ("COBOL0307: unexpected 'BLOCK'. A period
      *> may be missing ..."), because the error production that names a closed format's residue begins at an
      *> IDENTIFIER; it is now COBOL1941, the code this format's refusal has always carried.  The entry's
      *> clause list had already ENDED when the parser met BLOCK (PIC X(3) is a complete entry), which is
      *> why the refusal is reported where the clause list stands rather than where the entry's period is
      *> missing.  Refused at every edition: BLOCK is reserved in every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2533DE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(3) BLOCK CONTAINS 10.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb487-unrecognized-data-clause
*> rules: [FMT-13.16.2]
*> portable: unverified
*>---
      *> kb/Work PB487 - the CLOSED 13.16.2 Format-1 clause list.  The grammar used to end the list in
      *> `genericDataClause -> genericClause : IDENTIFIER (IDENTIFIER|literal)*`, a vendor-extension catch-all
      *> matching any run of words at the tail of a data description entry.  This program compiled CLEAN at
      *> every edition and ran, with WIBBLE and WOBBLE simply discarded - so a misspelled clause word, an
      *> undefined COMP-n, and every clause the compiler had not implemented all bound an entry the programmer
      *> did not write.  ISO 13.16.2's general format is a CLOSED list (rendered from the printed page, PDF
      *> p393 / printed folio 363) and 4.2.2 makes a general format the definition of what may be written, so
      *> the word is now NAMED: COBOL1941, at every edition and every strictness.  There is no dialect that
      *> admits it - a vendor extension is admitted only under the dialect that owns it, never by a catch-all,
      *> and this implementation declares no vendor dialect.
      *> Rejected at 85 as well as 2023: the general format is a closed list in every edition of the standard,
      *> and neither WIBBLE nor WOBBLE is a reserved word at any of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB487JK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) WIBBLE WOBBLE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb511-external-as-below-2002
*> rules: [FMT-13.16.2]
*> portable: unverified
*>---
      *> kb/Work PB511 — the BELOW-INTRODUCTION half. The EXTERNAL clause's `AS literal-1` is the shared
      *> externalizedNamePhrase, and that phrase is a COBOL-2002 introduction: X3.23-1985 prints it in no
      *> general format and makes AS a user-definable word (the user-word-as-2002 twin). So at --std 85 this
      *> program draws the ONE introduction gate every AS site shares — VersionConformancePass
      *> ParseArm.VisitExternalizedNamePhrase → constructs.json externalized-name-as-2002 → COBOL0900 —
      *> and NOT the bare `COBOL0901: 'AS' is a reserved word` the phrase drew before it had a grammar.
      *> BOTH ARMS ARE WRITTEN HERE ON PURPOSE (§2023:13.4.5.2 Formats 1/2/3 and §2023:13.16.2 Format 1 print the same
      *> `[ IS EXTERNAL [ AS literal-1 ] ]` slot): the FD arm and the data-description arm are one clause,
      *> and a gate that reached only one of them would be the repo's two-arm defect shape again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB511B85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NF ASSIGN TO "pb511-neg.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  NF IS EXTERNAL AS "PB511NF".
       01  NF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  NW IS EXTERNAL AS "PB511NW" PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb917-condition-value-twice
*> rules: [FMT-13.16.2]
*> portable: unverified
*>---
      *> kb/Work PB917 - ISO 5.2.6.2 and 5.2.7 (cite.py OK on both): an element printed once, with no ellipsis, is written at most once.  13.16.2 Format 3 is
      *> `88 condition-name-1 value-clause .` - ONE value clause; a second VALUE clause on the level-88 entry repeats it.  (A single value clause may list several
      *> values, 13.18.63.2: `VALUE 1 2`.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13PPB917CONDVALUETWICE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K PIC 9 VALUE 1.
           88  K-ODD VALUE 1 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF K-ODD DISPLAY "ODD".
           STOP RUN.
*>--- test
*> id: pb849-renames-entry-has-no-name
*> rules: [FMT-13.16.2, FMT-13.18.45.2]
*> portable: unverified
*>---
      *> ISO 13.16.2 format 2 (and 13.18.45.2) print the renames entry as
      *>     66 data-name-1 RENAMES data-name-4 [ THRU data-name-5 ] .
      *> data-name-1 is UNBRACKETED and is not an entry-name clause, so
      *> the entry must be named: omitting the name is not the format,
      *> and FILLER (13.18.20.2 format 3, the entry-name clause's filler
      *> format, which only format 1 carries) is not data-name-1 either.
      *> 13.18.33.4 GR2b: level 66 "may be used only as described by the
      *> renames format". Edition-independent. Before kb/Work PB849 both
      *> entries compiled CLEAN and evaporated with no diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB849NEG66.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X VALUE "A".
          05 B PIC X VALUE "B".
       66 RENAMES A THRU B.
       66 FILLER RENAMES A THRU B.
       PROCEDURE DIVISION.
           DISPLAY G
           STOP RUN.
*>--- test
*> id: pb5713-condition-name-table-value
*> rules: [FMT-13.16.2, SR-13.16.3-24]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.2 Format 3 prints the condition-name entry as
*>     88 condition-name-1 value-clause .
*> "where value-clause is described in 13.18.63, VALUE clause (condition-name format)", and
*> 13.16.3 SR24: "Format 3 or 4 is used for each condition-name." B-TWO's VALUE clause is the table
*> format (literal FROM (subscript) TO (subscript)), which is no condition-name format, so the program
*> shall be refused (COBOL7987). 2014 says it as a syntax rule (13.18.63.2 SR10, "Formats 1 and 2 shall
*> not be specified in a condition-name entry"). Before kb/Work PB5713 the entry bound a condition with
*> no value: IF B-TWO tested false silently and SET B-TWO TO TRUE crashed the compiler.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5713TV.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC 9 VALUE 2.
   88 B-TWO VALUES 2 FROM (1) TO (1).
PROCEDURE DIVISION.
    IF B-TWO DISPLAY "B IS TWO" END-IF
    SET B-TWO TO TRUE
    DISPLAY "NOT REFUSED"
    STOP RUN.
*>--- test
*> id: pb522-group-usage-copy-below-2002
*> rules: [GR-13.16.4-1, GR-13.16.4-2]
*> portable: unverified
*>---
      *> kb/Work PB522 — the NEGATIVE twin of conformance-suite/cases/8.5.2.5-Boolean-category/pb522_group_usage_travels_with_the_description.
      *> The clause whose travel that golden pins is a COBOL-2002 introduction, so the whole construct is refused
      *> below it: GROUP-USAGE (ISO §2023:13.18.29) with the TYPEDEF/TYPE family (§2023:13.18.58 / §2023:13.18.57) and SAME AS
      *> (§2023:13.18.49) — none of which exists in COBOL-85 — each gated by COBOL0900 at --std 85.
      *> The description copy is what the positive measures; this fixture keeps the copy from silently becoming
      *> reachable one edition too early.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB522GUGATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NDEF IS TYPEDEF GROUP-USAGE NATIONAL.
          02 NG1.
             03 NN PIC N(4).
       01 VIA-TYPE-N TYPE NDEF.
       01 SRC-N GROUP-USAGE NATIONAL.
          02 SNG.
             03 SNN PIC N(4).
       01 SAME-N SAME AS SRC-N.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY FUNCTION LENGTH(VIA-TYPE-N)
           DISPLAY FUNCTION LENGTH(SAME-N)
           STOP RUN.
*>--- test
*> id: pb79_group_usage_bit
*> rules: [GR-13.16.4-1, SR-13.18.29.3-2, GR-13.18.29.4-1, GR-13.18.29.4-3, GR-13.18.60.4-1, SR-14.9.8.3-2, GR-14.9.8.4-3, AR-15.3-3, RV-15.50.4-1, FMT-13.18.29.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB79 - GROUP-USAGE BIT (ISO 13.18.29): the group is a bit group AND a bit data item, class and category
      *> boolean, "treated as though it were an elementary data item of usage bit ... described with PICTURE 1(m),
      *> where m is the bit length of the group" (GR1 b): its operand value is its bit string (the subordinates'
      *> boolean positions in order - 8.5.1.6.3 rule 1 puts same-level bit items, elementary or bit group, at
      *> successive bit positions), a MOVE to / from it pads and truncates in boolean positions, FUNCTION LENGTH
      *> is its bit length (15.50.4 r1) with NO trailing filler (the 8.5.1.6.3 NOTE excludes "a record that is
      *> entirely a bit group"), BYTE-LENGTH its bytes. Data-model design D19 + D20. Also pinned: a group-level
      *> USAGE BIT clause applies to its PICTURE-1 subordinates (13.18.60.4 GR1 - the same rule GROUP-USAGE BIT
      *> implies; before D20 the leaves stayed display-form and G occupied 8 bytes), and a bit group NESTED in an
      *> alphanumeric group shares a byte with a preceding same-level bit item (rule 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB79BIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BG GROUP-USAGE BIT.
          05 B1 PIC 1(3) VALUE B"101".
          05 B2 PIC 1(5) VALUE B"11001".
          05 SUB.
             10 B3 PIC 1(4) VALUE B"0110".
       01 BR PIC 1(12) USAGE BIT.
       01 BS PIC 1(6) USAGE BIT.
       01 BD PIC 1(12).
       01 G USAGE BIT.
          05 GA PIC 1(5) VALUE B"10101".
          05 GB PIC 1(3) VALUE B"111".
       01 R2.
          05 P PIC 1(3) USAGE BIT VALUE B"110".
          05 Q GROUP-USAGE BIT.
             10 Q1 PIC 1(2) VALUE B"00".
             10 Q2 PIC 1(3) VALUE B"010".
          05 T PIC X VALUE "t".
      *> kb/Work PB173 - the REFERENCE-MODIFICATION legs. Data-model design D20 recorded this very gap: its
      *> "As built" paragraph lists "ref-mod read + write" for pb79_group_usage_national and OMITS it here.
       01 XM GROUP-USAGE BIT.
          05 XM1 PIC 1(4) VALUE B"1100".
          05 XM2 PIC 1(4) VALUE B"1010".
       01 XW GROUP-USAGE BIT.
          05 XW1 PIC 1(5) VALUE B"11111".
          05 XW2 PIC 1(7) VALUE B"0000000".
       01 XN GROUP-USAGE BIT.
          05 XN1 PIC 1(3) VALUE B"101".
          05 XNI GROUP-USAGE BIT.
             10 XN2 PIC 1(3) VALUE B"011".
      *> kb/Work PB173 - the OCCURS DEPENDING legs. A bit group may hold an occurs-depending table (13.18.29.3
      *> SR1 bars only a strongly-typed or VARIABLE-LENGTH group, and 8.5.1.12 makes neither an ODO table), so
      *> 13.18.38.4 GR8's current-extent rule and 13.18.29.4 GR1b's as-if PICTURE 1(m) meet on one operand.
       01 NN PIC 9 VALUE 4.
       01 XO GROUP-USAGE BIT.
          05 XO1 PIC 1(2) VALUE B"11".
          05 XOT PIC 1(3) OCCURS 1 TO 4 DEPENDING ON NN.
      *> kb/Work PB173 - the CONVERT ANY raw-storage legs. CVB is the ELEMENTARY twin of the bit group; CVD is
      *> the DISPLAY-form boolean control, whose carrier IS its storage (13.18.60.4 GR7).
       01 CVB PIC 1(8) USAGE BIT VALUE B"11001010".
       01 CVD PIC 1(8) VALUE B"11001010".
       01 CVR PIC X(20).
       PROCEDURE DIVISION.
           DISPLAY "LEN=" FUNCTION LENGTH(BG) " BYTES=" FUNCTION BYTE-LENGTH(BG).
           MOVE BG TO BR.
           DISPLAY "BR=[" BR "]".
           MOVE BG TO BS.
           DISPLAY "BS=[" BS "]".
           MOVE BG TO BD.
           DISPLAY "BD=[" BD "]".
           MOVE B"111100001111" TO BG.
           DISPLAY "B1=" B1 " B2=" B2 " B3=" B3.
           DISPLAY "BG=[" BG "]".
           IF BG = B"111100001111" DISPLAY "EQ" ELSE DISPLAY "NE" END-IF.
           MOVE B"1" TO BG.
           DISPLAY "BG=[" BG "]".
           IF (BG B-OR B"010000000000") = B"110000000000"
               DISPLAY "OR-EQ" ELSE DISPLAY "OR-NE" END-IF.
           DISPLAY "SUB-LEN=" FUNCTION LENGTH(SUB) " G-LEN=" FUNCTION LENGTH(G)
                   " G-BYTES=" FUNCTION BYTE-LENGTH(G).
           DISPLAY "R2-BYTES=" FUNCTION BYTE-LENGTH(R2) " Q-LEN=" FUNCTION LENGTH(Q).
           MOVE B"11" TO Q1.
           DISPLAY "Q=[" Q "] R2-T=[" T "]".
      *> ===== kb/Work PB173 - a bit group reference-modifies in BIT POSITIONS =====
      *> 8.4.3.3.3 SR1 last sentence: "For reference modification, bit group items and national group items are
      *> treated as elementary data items" - admitted AS AN ELEMENTARY ITEM, not through the group bullet.
      *> 13.18.29.4 GR1b makes that item PICTURE 1(m) of usage bit; 8.4.3.3.4 GR5a then: "If the usage of
      *> identifier-1 is bit, positions used in evaluation are bit positions". 8.4.3.3.4 GR6: the unique item
      *> keeps class, category and usage - boolean, bit.
      *> Before the fix the substrate was AsImage()'s PACKED bytes (ceil(m/8) characters) at BYTE offsets, so
      *> every leg below was a SILENT WRONG ANSWER: the read compared the wrong characters and the writes
      *> spliced characters into the packed image, which FromImage then redistributed.
      *> XM = 11001010 (m = 8).
           IF XM(1:3) = B"110" DISPLAY "RMR=OK"
              ELSE DISPLAY "RMR=WRONG [" XM(1:3) "]" END-IF.
      *> exact-width store: positions 1-2 <- 01, the tail untouched.
           MOVE B"01" TO XM(1:2).
           DISPLAY "RM1=[" XM "]".
      *> 14.6.8.6 - a SHORT source is "transferred ... into the corresponding boolean positions of the receiving
      *> data item, with zero fill or truncation to the right": 1 bit into a 3-bit slice gives 100, NOT a space
      *> fill. This is the leg that catches PlaceRenderer.Write's ref-mod pad reading raw Pic (null for a group).
           MOVE B"1" TO XM(3:3).
           DISPLAY "RM2=[" XM "]".
      *> 8.3.3.6.4 GR2 - a FIGURATIVE source fills EVERY position of the slice. The OTHER arm of the same pad
      *> defect: MoveEmitter's RefModSlice figurative fill made the identical raw-Pic read, nine files away.
           MOVE ALL ZERO TO XM(3:4).
           DISPLAY "RM3=[" XM "]".
      *> BYTE-BOUNDARY CROSSING - 12 bits pack into 2 characters, so a slice over positions 4..9 spans the
      *> packed-byte boundary, the case an 8-bit group cannot distinguish. XW = 111110000000.
           MOVE B"101010" TO XW(4:6).
           DISPLAY "RM4=[" XW "]".
      *> NESTED bit group - AsBits composes recursively (BitCarrierOf over the members), so the new place
      *> carries through a bit group inside a bit group. XN = 101011.
           IF XN(2:3) = B"010" DISPLAY "RM5=OK"
              ELSE DISPLAY "RM5=WRONG [" XN(2:3) "]" END-IF.
      *> COMPUTE RECEIVER - PB157 staged this loud (DiagnosticCatalog.RefModBitGroupSlice) precisely because the
      *> boolean channel counted BIT positions over a BYTE substrate. The model makes the units agree, so the
      *> containment and its descriptor are deleted and the receiver is an ordinary boolean one.
           COMPUTE XM(1:3) = B"101".
           DISPLAY "RM6=[" XM "]".
      *> ===== kb/Work PB173 - the OCCURS DEPENDING current extent, IN BIT POSITIONS =====
      *> 13.18.38.4 GR8 a): "If the data item referenced by data-name-1 is outside the group, only that part of
      *> the table area that is specified by the value of the data item referenced by data-name-1 at the start of
      *> the operation will be used." The bit group's part is counted in BIT positions (13.18.29.4 GR1b + 8.4.3.3.4
      *> GR5a), so at NN=2 the operand is 2 + 2*3 = 8 positions of the 14-position maximum - NOT the two PACKED
      *> characters the image channel counts. Before the fix the character-unit arithmetic gave a NEGATIVE fixed
      *> prefix (PhysicalWidth 2 - elem 1 * max 4 = -2) and the whole operand rendered as the EMPTY string, while
      *> the ref-mod slice read the full 14-position maximum: two alphabets and two extents on one operand.
           MOVE B"101" TO XOT(1).
           MOVE B"010" TO XOT(2).
           MOVE B"111" TO XOT(3).
           MOVE B"111" TO XOT(4).
           MOVE 2 TO NN.
           DISPLAY "ODO1=[" XO "]".
           DISPLAY "ODO2=[" XO(1:8) "]".
      *> a position past the current extent is outside the operand (8.4.3.3.4 item 5 b/c - EC-BOUND-REF-MOD). The
      *> ODO3/ODO4 legs that used to be here read and wrote XO(9:3) with checking off and pinned the space-padded
      *> read and the clamped write; an UNCHECKED violation now ends the run unit (kb/Work PB1707, owner decision
      *> R60 - the loud abort), so a golden cannot carry it and RefModUncheckedTerminationTests owns the witness
      *> over an occurs-depending group's current extent. The numbering is kept.
      *> the boolean-expression channel reads the SAME alphabet at the SAME extent (the comparison used to put
      *> the packed byte image against a boolean literal).
           IF XO = B"11101010" DISPLAY "ODO5=OK"
              ELSE DISPLAY "ODO5=WRONG [" XO "]" END-IF.
      *> GR8 a) receiving, WITHIN the extent: the whole-group bit receiver stores at the current extent and the
      *> unused table area is untouched (NN back to 4 shows the tail survived).
           MOVE B"00000000" TO XO.
           MOVE 4 TO NN.
           DISPLAY "ODO6=[" XO "]".
      *> ===== kb/Work PB173 - CONVERT's ANY raw-storage channel over a BIT SLICE =====
      *> 15.19.3 r7 asks for argument-1's STORAGE ("It is not necessary for the contents to be valid according
      *> to the usage"), and 8.4.3.3.4 GR5a makes a usage-bit operand's positions BIT positions while GR6 keeps
      *> the slice's class, category and usage - so a bit slice's storage is its PACKED bits, padded per 15.19.4
      *> r2 ("If the number of bits in argument-1 is not a multiple of those needed for a single alphanumeric
      *> character, the trailing portion needed to make up a complete multiple is padded with zero bits").
      *> Before the fix the sliced legs returned the '0'/'1' CHARACTERS (313130) while the unsliced legs
      *> correctly returned the packed byte - one operand, two encodings. XM is 10100010 here (after RM6).
           MOVE FUNCTION CONVERT(XM ANY ANUM HEX) TO CVR.
           DISPLAY "CV1=" CVR.
           MOVE FUNCTION CONVERT(XM(1:3) ANY ANUM HEX) TO CVR.
           DISPLAY "CV2=" CVR.
      *> the ELEMENTARY twin took the same arm and was wrong for the same reason (it predates the bit-group
      *> place entirely) - one arm fixes both.
           MOVE FUNCTION CONVERT(CVB ANY ANUM HEX) TO CVR.
           DISPLAY "CV3=" CVR.
           MOVE FUNCTION CONVERT(CVB(1:3) ANY ANUM HEX) TO CVR.
           DISPLAY "CV4=" CVR.
      *> ⛔ THE CONTROL THAT KEEPS THE FIX HONEST: a DISPLAY-form boolean is NOT packed - 13.18.60.4 GR7 makes
      *> usage DISPLAY "an alphanumeric coded character set", one character per boolean position, so its carrier
      *> IS its storage. This leg must keep returning the characters.
           MOVE FUNCTION CONVERT(CVD(1:3) ANY ANUM HEX) TO CVR.
           DISPLAY "CV5=" CVR.
           GOBACK.
END PROGRAM PB79BIT.
*>--- test
*> id: pb79_group_usage_national
*> rules: [GR-13.16.4-2, SR-13.18.29.3-3, GR-13.18.29.4-2, AR-15.3-9, RV-15.50.4-2, FMT-13.18.29.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB79 - GROUP-USAGE NATIONAL (ISO 13.18.29): the group is a national group, class and category national,
      *> "treated as though it were an elementary data item of usage national ... described with PICTURE N(m),
      *> where m is the length of the group" (GR2 b) - so it is Table 16's NATIONAL row on both sides of a MOVE
      *> (padded / truncated in national positions), compares as class national, is INSPECTed in national
      *> positions, is reference-modifiable as an elementary item (8.4.3.3.3 SR1 last sentence), and FUNCTION
      *> LENGTH returns its national positions (15.50.4 r2) while BYTE-LENGTH returns its bytes (2 per position).
      *> Data-model design D20.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB79NAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG GROUP-USAGE NATIONAL.
          05 N1 PIC N(2) VALUE N"ab".
          05 N2 PIC N(3) VALUE N"cde".
       01 NR PIC N(7) VALUE N"zzzzzzz".
       01 NS PIC N(3).
       01 CNT PIC 99 VALUE 0.
       01 NEST GROUP-USAGE NATIONAL.
          05 M1 PIC N VALUE N"1".
          05 M2.
             10 M3 PIC N(2) VALUE N"23".
       PROCEDURE DIVISION.
           DISPLAY "LEN=" FUNCTION LENGTH(NG) " BYTES=" FUNCTION BYTE-LENGTH(NG).
           MOVE NG TO NR.
           DISPLAY "NR=[" NR "]".
           MOVE NG TO NS.
           DISPLAY "NS=[" NS "]".
           MOVE N"xyz" TO NG.
           DISPLAY "N1=[" N1 "] N2=[" N2 "]".
           IF NG = N"xyz" DISPLAY "EQ" ELSE DISPLAY "NE" END-IF.
           MOVE N"aaaa" TO NG.
           INSPECT NG TALLYING CNT FOR ALL N"a".
           DISPLAY "CNT=" CNT.
           MOVE N"pqrst" TO NG.
           DISPLAY "RM=[" NG(2:3) "]".
           MOVE N"UV" TO NG(4:2).
           DISPLAY "NG=[" NG "]".
           DISPLAY "NEST=[" NEST "] LEN=" FUNCTION LENGTH(NEST) " M2-LEN=" FUNCTION LENGTH(M2).
           MOVE N"789" TO NEST.
           DISPLAY "M1=[" M1 "] M3=[" M3 "]".
           GOBACK.
END PROGRAM PB79NAT.
*>--- test
*> id: pb501-condition-name-entry-has-no-name
*> rules: [GR-13.16.4-3, FMT-13.16.2]
*> portable: unverified
*>---
      *> ISO 13.16.2, RENDERED from the printed page (folio 364 / PDF p394 - the whole verdict turns on one
      *> bracket, so the figure is read, never the OCR):
      *>     Format 3 (condition-name):  88 condition-name-1 value-clause .      <- NOT bracketed: required
      *>     Format 4 (validation):      88 [ condition-name-2 ] value-clause .  <- bracketed: optional
      *> Format 4's licence to omit the name does not stand alone: its value-clause is 13.18.63.2 format 5
      *> (content-validation-entry), whose figure ends in a REQUIRED { INVALID / VALID } choice. This entry
      *> carries no VALID or INVALID phrase, so it is not a format-4 entry, and it has no condition-name, so it
      *> is not a format-3 entry. 13.16.3 SR24 - "Format 3 or 4 is used for each condition-name" - leaves no
      *> third possibility, and the rule is edition-independent (measured identically at all four).
      *> Before kb/Work PB501 this compiled CLEAN at every edition and produced a .dll: `VALUE` opens the value
      *> clause rather than filling the name slot, so the entry parsed, and DataBinder.BindCondition's first
      *> statement returns on a missing data-name - the entry evaporated with no diagnostic at all.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB501NEGNONAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(2) VALUE 07.
          88 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "N=" WS-N
           STOP RUN.
*>--- test
*> id: pb485-level-88-not-condition-name
*> rules: [SR-13.16.3-1, GR-13.16.4-3, GR-13.18.33.4-2]
*> portable: unverified
*>---
      *> ISO 13.18.33.4 GR2c: "Level-number 88 may be used only as
      *> described by the condition-name format or the validation format
      *> of the data description entry." 13.16.2 gives both formats the
      *> same shape -- "88 [condition-name] value-clause ." -- so a body
      *> carrying a PICTURE is neither, and the entry is a format-1 entry
      *> at level 88, which 13.16.3 SR1 forbids. The test is "every clause
      *> is a value clause", NOT "the level is 88": deciding the format
      *> from the level-number would make GR2c vacuous. kb/Work PB485.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB485N9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(3) VALUE "ABC".
       88  BAD PIC 9.
       PROCEDURE DIVISION.
           DISPLAY V
           STOP RUN.
*>--- test
*> id: pb485-level-66-not-renames
*> rules: [SR-13.16.3-1, GR-13.18.33.4-2]
*> portable: unverified
*>---
      *> ISO 13.18.33.4 GR2b: "Level-number 66 is assigned to identify
      *> RENAMES entries and may be used only as described by the renames
      *> format of the data description entry." This entry carries a
      *> PICTURE and no RENAMES clause, so it is a 13.16.2 format-1 entry
      *> written at level 66, and 13.16.3 SR1 bounds a format-1 entry to
      *> "77 or 1 through 49". The FORMAT axis is independent of the
      *> SECTION axis COBOL1746 screens: 66 is perfectly legal in
      *> working-storage under 13.18.33.3 SR5 -- as a RENAMES entry.
      *> kb/Work PB485.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB485N8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(3) VALUE "ABC".
       66  BAD PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY V
           STOP RUN.
