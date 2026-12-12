      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4305-display-signed-numeric-literal-at-85
      *> rules: [FMT-14.9.11.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - the edition half of
      *>   pb4305_display_signed_numeric_literal_2002. COBOL-85
      *>   displayed an unsigned numeric literal only (2002 Annex F.2
      *>   item 46). Expected: COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305NDS.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY -5
           STOP RUN.
      *>--- test
      *> id: pb4305_display_signed_numeric_literal_2002
      *> rules: [FMT-14.9.11.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - The DISPLAY format names literal-1 with no
      *>   restriction on its sign (2002 Annex F.2 item 46: "If the
      *>   literal in a DISPLAY statement is numeric, it may be
      *>   signed"); 14.9.11.4 GR1 leaves the conversion to the device
      *>   to the implementor, which shows the literal as written.
      *>   Expected: "-5" and "+7". It fails if a signed literal is
      *>   refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305DS.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY -5
           DISPLAY +7
           GOBACK.
       END PROGRAM PB4305DS.
      *>--- test
      *> id: pb5074-display-decimal-literal-at-85
      *> rules: [FMT-14.9.11.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5074 - the edition half of
      *>   pb5074_display_decimal_literal_2002. 1985 VI.6.10.3 SR2:
      *>   "If literal-1 is numeric, then it must be an unsigned
      *>   integer." 1.5 is no integer. Expected: COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5074NDD.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY 1.5
           STOP RUN.
      *>--- test
      *> id: pb5074_display_decimal_literal_2002
      *> rules: [FMT-14.9.11.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5074 - 14.9.11.3 prints no rule on a numeric
      *>   literal-1, so a literal with a fractional part is a DISPLAY
      *>   operand; 14.9.11.4 GR1 leaves the conversion to the device
      *>   to the implementor, which shows the literal as written.
      *>   Expected: "1.5". It fails if the literal is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5074DD.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY 1.5
           GOBACK.
       END PROGRAM PB5074DD.
      *>--- test
      *> id: pb148_display_zero_length
      *> rules: [GR-14.9.11.4-1]
      *> accept: [2023]
      *> portable: unverified
      *>---
       >>REF-MOD-ZERO-LENGTH ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB148ZL.
      *> kb/Work PB148 - ISO 14.9.11.4 GR1: "If an operand is a
      *> zero-length data item or a zero-length literal, no data is
      *> transferred for that operand." Three shapes between the
      *> brackets: the zero-length literal, a zero-occurrence ODO group,
      *> and a zero-length reference-modification slice (legal under
      *> >>REF-MOD-ZERO-LENGTH ON, 8.4.3.3.3).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 G.
          05 T OCCURS 0 TO 3 TIMES DEPENDING ON N PIC X.
       01 WS-A PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "[" "" G WS-A(1:0) "]"
           GOBACK.
       END PROGRAM PB148ZL.
      *>--- test
      *> id: l1_display_transfer_size
      *> rules: [GR-14.9.11.4-2, GR-14.9.11.4-5, DOC-A.1-58]
      *> accept: [85, 2002, 2023]
      *>---
      *> ISO §2023:14.9.11.4 GR2 DISPLAY statement — the implementor-defined SIZE OF A DATA TRANSFER (Annex A.1
      *> item 58, docs/CONFORMANCE.md#DOC-A.1-58).
      *>   python scripts/spec/cite.py --check 14.9.11.4 "The implementor shall define, for each device, the size
      *>   of a data transfer."  ->  OK  §2023:14.9.11.4 GR2
      *>
      *> THE DETERMINATION UNDER TEST (row 58): **Unbounded.** The standard display device is a byte stream and
      *> imposes no transfer size, so GR4's arm is ALWAYS the one taken and GR5's splitting arm is unreachable:
      *>   python scripts/spec/cite.py --check 14.9.11.4 "If the device is capable of receiving data of the same
      *>   size as the data item being transferred, then the data item is transferred."  ->  OK  §2023:14.9.11.4 GR4
      *>   python scripts/spec/cite.py --check 14.9.11.4 "the data beginning with the leftmost character is
      *>   stored aligned to the left in the receiving device"  ->  OK  §2023:14.9.11.4 GR5a
      *> GR5 a) is what a BOUNDED transfer size would do: an operand larger than one transfer is stored in
      *> pieces, "and the remaining data is then transferred according to General rules 4 and 5" — a second
      *> transfer, and on a line device a second LINE, because GR10 only resets the positioning after the LAST
      *> operand. So the observable of "unbounded" is: however large the sending item, ONE line comes out.
      *>
      *>   line 1  ⛔ THE MEASUREMENT. 2,000 character positions in ONE DISPLAY, emitted as ONE line. Every
      *>           device transfer size a terminal or print device has ever had (80, 120, 132, 256, 512, 1024)
      *>           is smaller than this operand, so any of them would fold it into 2 or more lines under GR5 a)
      *>           and the byte comparison would fail. The content is `ALL "0123456789"`, which fills the
      *>           2,000-position receiver with exactly 200 repetitions — §2023:8.3.3.6.4 GR2, the fixed-length
      *>           association arm ("the string of characters is repeated character by character until the
      *>           size of the resultant string is greater than or equal to the number of character positions
      *>           in the associated data item ... then truncated from the right"); GR3 governs only when the
      *>           length is NOT specified by the context, which a PIC X(2000) receiver specifies. The
      *>           repeated literal makes a fold at ANY column visible, not merely one at a multiple of ten.
      *>   line 2  GR6, the multi-operand sending item: "the size of the sending item is the sum of the sizes
      *>           associated with the operands, and the values of the operands are transferred in the sequence
      *>           in which the operands are encountered WITHOUT MODIFYING THE POSITIONING OF THE DEVICE between
      *>           the successive operands".
      *>           python scripts/spec/cite.py --check 14.9.11.4 "the size of the sending item is the sum of the
      *>           sizes associated with the operands"  ->  OK  §2023:14.9.11.4 GR6
      *>           FIVE operands totalling 1 + 5 + 2 + 5 + 1 = 14 positions come out as fourteen contiguous
      *>           characters on one line, with no separator and no repositioning: [ABCDE][ABCDE].
      *>   line 3  the run continued; nothing about the long transfer was diagnosed or truncated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DSPXFR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC X(2000).
       01 MID PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN.
           MOVE ALL "0123456789" TO BIG
           DISPLAY BIG
           DISPLAY "[" MID "][" MID "]"
           DISPLAY "TAIL=SEEN"
           EXIT PROGRAM.
       END PROGRAM L1DSPXFR.
      *>--- test
      *> id: pb243_display_all_literal_kinds
      *> rules: [GR-14.9.11.4-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.11.4 GR3, DISPLAY of ALL literal-1 over the literal
      *> kinds COBOL 2002 introduced: "only a single occurrence of the
      *> figurative constant is displayed. A figurative constant other
      *> than ALL national literal shall be the alphanumeric
      *> representation of that figurative constant."
      *>   cite.py --check 14.9.11.4 "only a single occurrence of the
      *>   figurative constant is displayed"  ->  OK  §2023:14.9.11.4 GR3
      *> Literal-1 "shall be an alphanumeric, boolean, or national
      *> literal, any of which may be a concatenation expression" -> OK
      *> §2023:8.3.3.6.3 2). With no length from context, "The length of the
      *> string is the length of literal-1" -> OK §2023:8.3.3.6.4 GR3, so ONE
      *> occurrence is the literal once. kb/Work PB243 (the
      *> BoundAllLiteral arm of OperandText.AsString); the COBOL-85
      *> formats are 85/pb243_display_all_literal.
      *> line 1  ALL X"4142": the hexadecimal alphanumeric literal is
      *>        "AB"; displayed once -> AB.
      *> line 2  ALL N"XY" and ALL NX"0041": the national carve-out
      *>        of GR3's second sentence; once each -> XY, A.
      *> line 3  ALL B"101" and ALL BX"A" (boolean 1010): a boolean
      *>        figurative takes its alphanumeric representation, the
      *>        characters '0'/'1' (docs/CONFORMANCE.md DOC-A.1-56: "a
      *>        boolean prints its '0'/'1' characters"); once each.
      *> line 4  the CONTRAST: the same national and boolean literals
      *>        associated with a 4- and a 6-position item ARE repeated
      *>        (§2023:8.3.3.6.4 GR2: "the string of characters is repeated
      *>        character by character until the size of the
      *>        resultant string is greater than or equal to the
      *>        number of character positions" -> OK §2023:8.3.3.6.4 GR2).
      *> line 5  ALL over a concatenation expression: §2023:8.8.3.2 SR1
      *>        bars an ALL figurative as a concatenation OPERAND
      *>        ("Neither literal-1 nor literal-2 shall be a figurative
      *>        constant that begins with the word ALL" -> OK §2023:8.8.3.2
      *>        1)), so ALL "AB" & "C" is ALL ("AB" & "C") = ALL "ABC"
      *>        (§2023:8.8.3.3 GR2) -> ABC once; the reading that binds ALL
      *>        to "AB" alone would print AC ("When a figurative
      *>        constant is specified in a concatenation expression,
      *>        the length of the string is one character" -> OK
      *>        §2023:8.3.3.6.4 GR3a) and fail. Beside it, the same
      *>        figurative associated with 7 positions -> ABCABCA.
      *> Below 2002 each literal kind is its own introduction diagnostic
      *> (negative/pb1545-hex-alphanumeric-literal-below-2002,
      *> negative/pb71-all-national-figurative-below-2002,
      *> negative/r03-hex-national-literal-at-85,
      *> negative/pb71-all-boolean-figurative-below-2002,
      *> negative/pb1627-all-literal-concat-below-2002).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB243A02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N4 PIC N(4) VALUE ALL N"XY".
       01 B6 PIC 1(6) VALUE ALL B"101".
       01 F7 PIC X(7) VALUE ALL "AB" & "C".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "1[" ALL X"4142" "]"
           DISPLAY "2[" ALL N"XY" "][" ALL NX"0041" "]"
           DISPLAY "3[" ALL B"101" "][" ALL BX"A" "]"
           DISPLAY "4[" N4 "][" B6 "]"
           DISPLAY "5[" ALL "AB" & "C" "][" F7 "]"
           GOBACK.
       END PROGRAM PB243A02.
      *>--- test
      *> id: pb243_display_all_literal
      *> rules: [GR-14.9.11.4-3, 1985-GR-VI.6.10.4-3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The test DISPLAYs a
      *> symbolic-character, which "represents the character whose
      *> ordinal position in the native character set is specified by
      *> integer-1" (§1985:VI.4.5.4 GR8), so the character shown is the
      *> native set's, the implementor's. the test DISPLAYs the ALL
      *> form of a figurative word or symbolic-character, whose device
      *> form the implementor defines (§1985:VI.6.10.4 GR1: "Any
      *> conversion of data required between literal-1 or the data item
      *> referenced by identifier-1 and the hardware device is defined
      *> by the implementor"). No portable program observes the
      *> expected lines, so the test stays out of the portable suite
      *> and WiseOwl alone runs it.
      *> ISO §2023:14.9.11.4 GR3, DISPLAY of a figurative constant: "only a
      *> single occurrence of the figurative constant is displayed".
      *>   cite.py --check 14.9.11.4 "only a single occurrence of the
      *>   figurative constant is displayed"  ->  OK  §2023:14.9.11.4 GR3
      *> kb/Work PB243: the BARE-figurative arm of OperandText.AsString
      *> was pinned (2002/ca3_figurative_display_pcs); its ALL literal-1
      *> arm (BoundAllLiteral) was pinned by nothing. This golden pins
      *> every figurative format COBOL-85 has in a DISPLAY operand.
      *> Each line is bracketed so a missing or repeated occurrence, or
      *> a stray separator, changes the bytes.
      *> line 1  ALL "AB" -> AB. §2023:8.3.3.6.4 GR3c: with no length
      *>        from context "The length of the string is the length
      *>        of literal-1" -> OK §2023:8.3.3.6.4 GR3; so ONE occurrence
      *>        is the literal once. A repeating implementation (the
      *>        MOVE arm) prints ABAB..., a one-character one prints A.
      *> line 2  the same over a 3- and a 1-character literal-1.
      *> line 3  ALL symbolic-character-1 (Format 7) and the bare
      *>        symbolic-character: STAR IS 43 is "the coded
      *>        character at ordinal position integer-1 in the native
      *>        alphanumeric character set" -> OK §2023:12.3.7.4 GR11b;
      *>        the native set is UTF-16, ordinal n = code point n-1
      *>        (docs/CONFORMANCE.md DOC-A.1-188), so 43 is "*", once.
      *> line 4  ALL ZEROES / ALL SPACES / ALL QUOTES: "When a
      *>        figurative constant is other than ALL literal-1, the
      *>        length of the string is one character" -> OK
      *>        §2023:8.3.3.6.4 GR3b; values per §2023:8.3.3.6.4 GR1 ('0',
      *>        space, '"'). The space sits between brackets, so the
      *>        harness's trailing-space trim (kb/Work PB150) cannot
      *>        hide it.
      *> line 5  the CONTRAST: the same ALL "AB" associated with a
      *>        6-position item IS repeated (§2023:8.3.3.6.4 GR2: "the
      *>        string of characters is repeated character by
      *>        character until the size of the resultant string is
      *>        greater than or equal to the number of character
      *>        positions" -> OK §2023:8.3.3.6.4 GR2), so line 1's single
      *>        occurrence is DISPLAY's rule and not the literal's.
      *> The 2002 literal kinds (X, N, NX, B, BX and the concatenation
      *> expression) are 2002/pb243_display_all_literal_kinds; each is
      *> rejected at 85 by its literal's own introduction gate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB243A85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS STAR IS 43.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC X(6) VALUE ALL "AB".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "1[" ALL "AB" "]"
           DISPLAY "2[" ALL "XYZ" "][" ALL "Q" "]"
           DISPLAY "3[" ALL STAR "][" STAR "]"
           DISPLAY "4[" ALL ZEROES "][" ALL SPACES "][" ALL QUOTES "]"
           DISPLAY "5[" F "]"
           EXIT PROGRAM.
       END PROGRAM PB243A85.
      *>--- test
      *> id: ca3_figurative_display_pcs
      *> rules: [GR-14.9.11.4-3, GR-14.9.11.4-6]
      *> accept: [85, 2002]
      *>---
      *> CA3 (CONFORMANCE-FIX-QUEUE): when HIGH-VALUE / LOW-VALUE is referenced at runtime (DISPLAY included, ISO
      *> §2023:8.3.3.6.4 GR6/GR7 + NOTE 2) it is the character with the highest / lowest ordinal position in the runtime
      *> alphanumeric PROGRAM COLLATING SEQUENCE — NOT the native pin. Under ALPHABET AL (Z..A occupy the first 26
      *> positions) the LOWEST position is 'Z', so LOW-VALUE = 'Z'. A MOVE of the figurative already threaded the
      *> PCS (WS = 'Z'); DISPLAY of the BARE figurative ignored it and emitted the native pin X"00" — a GR6/GR7
      *> divergence and an internal inconsistency with the MOVE path. Both paths now agree ('Z').
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CA3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XX PROGRAM COLLATING SEQUENCE AL.
       SPECIAL-NAMES. ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE LOW-VALUE TO WS-X
           DISPLAY "MOVED=" WS-X
           DISPLAY "BARE=" LOW-VALUE
           EXIT PROGRAM.
       END PROGRAM CA3.
      *>--- test
      *> id: pb189_dynamic_table_element_operand
      *> rules: [GR-14.9.11.4-4]
      *> accept: [2014]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB189DYNELEM.
      *> kb/Work PB189 - A SUBSCRIPTED ELEMENT OF A DYNAMIC-CAPACITY
      *> TABLE IS AN ORDINARY FIXED-LENGTH GROUP OPERAND.
      *> 8.5.1.12.1: "A variable-length group is a group item whose
      *> data description has at least one dynamic-length elementary
      *> item or dynamic-capacity table as a subordinate item. All
      *> other group items are referred to as fixed-length groups" -
      *> THE DYNAMIC AXIS BELONGS TO THE TABLE; ONE OCCURRENCE OF GT
      *> HAS NO SUCH SUBORDINATE. 14.9.11.4 GR4 TRANSFERS "THE DATA
      *> ITEM BEING TRANSFERRED" - THE ELEMENT - AND 14.9.11.3 SR1
      *> EXCLUDES ONLY CLASS MESSAGE-TAG, OBJECT OR POINTER. SO
      *> DISPLAY GT(n) SHOWS THE ELEMENT'S IMAGE: ZONED GT-N THEN GT-A.
      *> THE ELEMENT IS OBSERVED AT TWO CAPACITIES ALONGSIDE THE
      *> WHOLE-GROUP DISPLAY (A.1 ITEM 57 FORMAT, EVERY OCCURRENCE AT
      *> CURRENT CAPACITY) SO THE TWO ARE SEEN TO AGREE; OCCURRENCE 2,
      *> GROWN BUT UNTOUCHED, SHOWS THE DOCUMENTED SEED "00 ".
      *> THE SAME OPERAND AS A MOVE SENDER/RECEIVER (14.9.25.4 GR4 -
      *> A GROUP MOVE), REFERENCE-MODIFIED, AND AS A CALL ARGUMENT.
      *> BEFORE THE FIX EVERY ONE OF THESE WAS A RUN-TIME TIER-C LOUD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 GP PIC X(3) VALUE "PFX".
          05 GT OCCURS DYNAMIC CAPACITY IN CAP FROM 1.
             10 GT-N PIC 9(2).
             10 GT-A PIC X.
       01 X PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 42 TO GT-N(1)
           MOVE "a" TO GT-A(1)
           DISPLAY "E1=[" GT(1) "]"
           DISPLAY "G1=[" G "]"
           MOVE 7 TO GT-N(3)
           MOVE "c" TO GT-A(3)
           DISPLAY "E1=[" GT(1) "] E2=[" GT(2) "] E3=[" GT(3) "]"
           DISPLAY "G2=[" G "]"
           MOVE GT(3) TO X
           DISPLAY "M=[" X "]"
           MOVE "99z" TO GT(2)
           DISPLAY "W=[" GT-N(2) "|" GT-A(2) "]"
           DISPLAY "R=[" GT(3)(2:2) "]"
           CALL "PB189SUB" USING GT(1)
           DISPLAY "C=[" GT(1) "]"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB189SUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
           DISPLAY "L=[" L "]"
           MOVE "77q" TO L
           GOBACK.
       END PROGRAM PB189SUB.
       END PROGRAM PB189DYNELEM.
      *>--- test
      *> id: pb164_vlg_display
      *> rules: [GR-14.9.11.4-4, GR-14.9.11.4-6, GR-14.9.11.4-7, DOC-A.1-57]
      *> accept: [2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB164VLG.
      *> kb/Work PB164 - THE VARIABLE-LENGTH-GROUP DISPLAY FORMAT.
      *> 14.9.11.4 GR7: "If identifier-1 references a variable-length
      *> group, the format in which its contents are displayed is
      *> defined by the implementor" - AND A.1 ITEM 57 MAKES THE
      *> DETERMINATION REQUIRED DOCUMENTATION (docs/CONFORMANCE.md
      *> row 57). OURS: THE MEMBERS' IMAGES IN DECLARATION ORDER, EACH
      *> DYNAMIC MEMBER AT ITS CURRENT EXTENT - A DYNAMIC-CAPACITY
      *> TABLE EVERY OCCURRENCE AT CURRENT CAPACITY, A DYNAMIC LENGTH
      *> ITEM ITS CURRENT CONTENT - THE 15.50.4 r7 GEOMETRY IN
      *> BYTES. FUNCTION LENGTH(G) AND THE DISPLAYED WIDTH ARE BOTH
      *> SHOWN AT TWO EXTENTS SO THE RELATIONSHIP IS OBSERVED, NOT
      *> ASSUMED - AND SINCE kb/Work PB327 THEY ARE EQUAL AT BOTH:
      *> THE NATIONAL MEMBER GN CONTRIBUTES ITS TWO STORAGE BYTES TO
      *> THE DISPLAYED IMAGE, NOT ONE CHARACTER PER POSITION, SO THE
      *> "ONE SANCTIONED DIVERGENCE" ROW 57 USED TO RECORD IS GONE.
      *> GN HOLDS U+4142 (CHAR-NATIONAL ORDINAL 16707 - 15.16.4 r1
      *> MAKES POSITION n THE CODE POINT n-1), WHOSE UTF-16BE BYTES
      *> ARE 0x41 0x42 = "AB": THE IMAGE IS PRINTABLE AND ITS ORDER
      *> IS PINNED - A LITTLE-ENDIAN PAIR WOULD SHOW "BA".
      *> (AN UNTOUCHED GROWN OCCURRENCE SHOWS THE SEEDED WELL-FORMED
      *> DEFAULT - ZONED ZEROS / SPACES - OUR DOCUMENTED CRASH-SAFE
      *> SEED FOR THE INITIALIZED-ABSENT LATITUDE.)
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 GP PIC X(3) VALUE "PFX".
          05 GT OCCURS DYNAMIC CAPACITY IN CAP FROM 1.
             10 GT-N PIC 9(2).
             10 GT-A PIC X.
          05 GD PIC X DYNAMIC LENGTH.
          05 GN PIC N(1).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION CHAR-NATIONAL(16707) TO GN
           MOVE 42 TO GT-N(1)
           MOVE "a" TO GT-A(1)
           DISPLAY "L1=" FUNCTION LENGTH(G)
           DISPLAY "G1=[" G "]"
           MOVE 7 TO GT-N(3)
           MOVE "c" TO GT-A(3)
           MOVE "xyz" TO GD
           DISPLAY "L2=" FUNCTION LENGTH(G)
           DISPLAY "G2=[" G "]"
           GOBACK.
       END PROGRAM PB164VLG.
      *>--- test
      *> id: pb164_comp5_group_image
      *> rules: [GR-14.9.11.4-6]
      *> accept: [2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB164GI.
      *> kb/Work PB164 wave 1 - the image predicate on the ONE ByteForm
      *> table: COMP-5 and BINARY-CHAR..DOUBLE leaves have a PINNED
      *> radix-2 big-endian byte form of StorageWidth bytes (A.1 items
      *> 205/208/215), so a group containing them IS image-capable. The
      *> DISCRIMINATING legs (the review fleet caught a same-shape group
      *> MOVE riding the memberwise fast path that never consults the
      *> predicate):
      *> X - MOVE G TO XB then XB TO G2 forces AsImage AND FromImage
      *> through the alphanumeric intermediary (14.9.25.4 GR4: a group
      *> move "is treated exactly as if it were an alphanumeric to
      *> alphanumeric elementary move ... no conversion" - the bytes
      *> travel, and each leaf decodes its own bytes back). W - the
      *> same round trip for an UNSIGNED 8-byte COMP-5 carrier (ulong;
      *> the codec's unsigned lanes, whose absence made the generated
      *> C# uncompilable). A - CALL BY REFERENCE: "the activated
      *> runtime element operates as if the formal parameter occupies
      *> the same storage area as the argument" (14.2.3 GR8), so the
      *> callee's writes to BOTH leaves are the caller's.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 C5 PIC 9(4) COMP-5 VALUE 513.
          05 BS USAGE BINARY-SHORT VALUE 258.
       01 G2.
          05 C5-2 PIC 9(4) COMP-5.
          05 BS-2 USAGE BINARY-SHORT.
       01 XB PIC X(4).
       01 GW.
          05 W10 PIC 9(10) COMP-5 VALUE 9876543210.
          05 WF PIC X(2) VALUE "ok".
       01 GW2.
          05 W10-2 PIC 9(10) COMP-5.
          05 WF-2 PIC X(2).
       01 XW PIC X(10).
       PROCEDURE DIVISION.
       MAIN.
           MOVE G TO XB
           MOVE XB TO G2
           DISPLAY "X=[" C5-2 " " BS-2 "]"
           MOVE GW TO XW
           MOVE XW TO GW2
           DISPLAY "W=[" W10-2 " " WF-2 "]"
           CALL "SUB164GI" USING G
           DISPLAY "A=[" C5 " " BS "]"
           GOBACK.
       END PROGRAM PB164GI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB164GI.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG.
          05 LC5 PIC 9(4) COMP-5.
          05 LBS USAGE BINARY-SHORT.
       PROCEDURE DIVISION USING LG.
       MAIN.
           ADD 1 TO LC5
           ADD 1 TO LBS
           GOBACK.
       END PROGRAM SUB164GI.
