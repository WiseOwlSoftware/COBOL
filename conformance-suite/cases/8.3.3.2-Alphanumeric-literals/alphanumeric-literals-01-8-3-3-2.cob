      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: da3_hex_literal_operand
      *> rules: [GR-8.3.3.2.4-2]
      *> accept: [2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DA3HEXOPERAND.
      *> DA3 - A HEXADECIMAL-ALPHANUMERIC LITERAL IS AN ALPHANUMERIC
      *> LITERAL. 8.3.3.2 FORMAT 2 IS THE HEXADECIMAL FORMAT *OF* THE
      *> ALPHANUMERIC LITERAL, AND 8.3.3.2.1 MAKES EVERY FORMAT OF IT
      *> "OF THE CLASS AND CATEGORY ALPHANUMERIC". SO X"..." BELONGS
      *> WHEREVER AN ALPHANUMERIC LITERAL BELONGS.
      *>
      *> ⛔ IT DID NOT. A RELATION CONDITION STAGED LOUD AT RUN TIME
      *> ("comparison operand") WHILE THE SAME LITERAL WORKED IN A
      *> MOVE - BECAUSE THE "NON-NUMERIC LITERAL -> OPERAND" CHAIN
      *> EXISTED IN *THREE* HAND-MAINTAINED COPIES AND ONLY TWO HAD
      *> THE HEX ARM. THE FIX EXTRACTED ONE MAPPING; THIS GOLDEN PINS
      *> ALL THREE POSITIONS SO A FOURTH COPY CANNOT DRIFT AGAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(2) VALUE "ab".
       01 T PIC X(4) VALUE SPACES.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
      *> POSITION 1 - A RELATION CONDITION (8.8.4.2.1 ADMITS A
      *> LITERAL ON EITHER SIDE). X"6162" IS "ab".
           IF A = X"6162"
               DISPLAY "CMP=EQ"
           ELSE
               DISPLAY "CMP=NE"
           END-IF.
      *> POSITION 2 - A MOVE SENDING OPERAND.
           MOVE X"6162" TO T.
           DISPLAY "MOV=[" T "]".
      *> POSITION 3 - AN INTRINSIC ARGUMENT. 15.x ADMITS AN
      *> ALPHANUMERIC LITERAL, AND THIS IS ONE.
           COMPUTE R = FUNCTION LENGTH(X"61626364").
           DISPLAY "LEN=" R.
           MOVE FUNCTION UPPER-CASE(X"6162") TO T.
           DISPLAY "UPP=[" T "]".
           GOBACK.
       END PROGRAM DA3HEXOPERAND.
      *>--- test
      *> id: pb2919_hex_literal_ff_is_the_storage_byte
      *> rules: [GR-8.3.3.2.4-4, GR-8.3.3.2.4-5, DOC-A.1-95]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB2919 - THE BYTE 0xFF HAS ONE CHARACTER. A hexadecimal
      *> alphanumeric literal X"hh" is the alphanumeric character whose
      *> bit configuration is hh:
      *>   cite.py --check 8.3.3.2.4 "each of which has the bit
      *>     configuration specified by one occurrence of
      *>     hex-character-sequence-1"  -> OK  §2023:8.3.3.2.4 GR4
      *> A binary item's storage is two's complement, most significant
      *> byte first (§2023:13.18.60.4 GR4 leaves the precise representation
      *> to the implementor, docs/CONFORMANCE.md DOC-A.1-205):
      *>   cite.py --check 13.18.60.4 "The USAGE BINARY clause
      *>     specifies that a radix of 2 is used to represent a numeric
      *>     item in the storage of the computer"  -> OK  §2023:13.18.60.4 GR4
      *> so S = -2 in PIC S9(9) COMP is the four bytes FF FF FF FE, and
      *> an alphanumeric REDEFINES of it is the string of those four
      *> bytes (§2023:13.18.44.4 GR1: the redefining item's storage starts
      *> at the first bit of the redefined item). Byte 0xFF is the
      *> character U+FFFF, the native
      *> HIGH-VALUE, in EVERY byte-to-character image (the storage-byte
      *> law, docs/CONFORMANCE.md DOC-A.1-31), so the literal that
      *> spells the same bytes is the same string.
      *> DERIVATION OF EVERY .out LINE:
      *>   MOVE -2 TO S; GX = X"FFFFFFFE"           -> EQ-LIT
      *>   MOVE X"FFFFFFFE" TO HX; the binary T is
      *>     the two's-complement value -2          -> T=-0000002
      *>   S and T hold the same value, so GX = HX  -> EQ-IMAGE
      *>   MOVE ALL X"FF" TO HX: T = -1, and it is
      *>     the same string as HIGH-VALUES         -> ALLFF-T=-0000001
      *>                                               ALLFF-HV
      *>   X"FF" = HIGH-VALUE in an alphanumeric
      *>     item; its ordinal is the last (65536)  -> XFF-HV, ORD=65536
      *>   U+00FF (FUNCTION CHAR(256)) is a different character,
      *>     below HIGH-VALUE                       -> YU-NOT-HV
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2919HX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 S PIC S9(9) COMP.
       01 GX REDEFINES G PIC X(4).
       01 H.
          05 T PIC S9(9) COMP.
       01 HX REDEFINES H PIC X(4).
       01 XA PIC X.
       01 TS PIC -9(7).
       01 OV PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           MOVE -2 TO S.
           IF GX = X"FFFFFFFE" DISPLAY "EQ-LIT" ELSE DISPLAY "NE-LIT"
           END-IF.
           MOVE X"FFFFFFFE" TO HX.
           MOVE T TO TS.
           DISPLAY "T=" TS.
           IF GX = HX DISPLAY "EQ-IMAGE" ELSE DISPLAY "NE-IMAGE"
           END-IF.
           MOVE ALL X"FF" TO HX.
           MOVE T TO TS.
           DISPLAY "ALLFF-T=" TS.
           IF HX = HIGH-VALUES DISPLAY "ALLFF-HV" ELSE
               DISPLAY "ALLFF-NOT-HV"
           END-IF.
           MOVE X"FF" TO XA.
           IF XA = HIGH-VALUE DISPLAY "XFF-HV" ELSE
               DISPLAY "XFF-NOT-HV"
           END-IF.
           MOVE FUNCTION ORD(XA) TO OV.
           DISPLAY "ORD=" OV.
           MOVE FUNCTION CHAR(256) TO XA.
           IF XA = HIGH-VALUE DISPLAY "YU-HV" ELSE DISPLAY "YU-NOT-HV"
           END-IF.
           GOBACK.
       END PROGRAM PB2919HX.
      *>--- test
      *> id: pb1615-literal-above-160-below-2014
      *> rules: [SR-8.3.3.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB1615 - below COBOL-2014 the alphanumeric literal
      *> is bounded at 160 positions, not the 8,191 of 8.3.3.2.3 1)
      *> (constructs row literal-length-8191-2014, VCR row 7.43,
      *> derived). The 200-position literal below draws COBOL0814
      *> at --std 85 and --std 2002 - a LENGTH error, so also under
      *> --permissive. The positive twin at 2014 is
      *> pb1615_literal_over_160_positions; the 160-position boundary
      *> twin, legal everywhere, is pb1615_literal_160_positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1615N200.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(200).
       PROCEDURE DIVISION.
           MOVE "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABBBBBBBBBBBBBBB
      -    "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB
      -    "BBBBBBBBBBBBBBBBBBBBBBBBB" TO W.
           STOP RUN.
      *>--- test
      *> id: pb1615_literal_160_positions
      *> rules: [SR-8.3.3.2.3-1]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB1615 - the alphanumeric literal LENGTH bound is
      *> edition-keyed. 8.3.3.2.3 1): "The length of an alphanumeric
      *> literal, excluding the separators that delimit the literal,
      *> shall be less than or equal to 8,191 alphanumeric character
      *> positions" (cite.py --check OK 1)). That number is the
      *> 2014 and 2023 bound; COBOL-85 and COBOL-2002 bound the
      *> literal at 160 (constructs row literal-length-8191-2014,
      *> VCR row 7.43, derived). A literal of EXACTLY 160 positions is
      *> therefore legal at every edition: this program is the
      *> boundary twin of pb1615_literal_over_160_positions.
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   The literal is 80 "A" then 80 "B", moved to the 160-position
      *>   item W (same size: no padding, no truncation). Position 80
      *>   is the last "A" and 81 the first "B", so W(80:2) is AB;
      *>   position 160 is the last "B". A compiler that dropped or
      *>   mis-joined a continuation line shifts both reads.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1615L160.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(160).
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAABBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB
      -    "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB" TO W.
           DISPLAY "[" W(80:2) "]"
           DISPLAY "[" W(160:1) "]"
           EXIT PROGRAM.
       END PROGRAM PB1615L160.
      *>--- test
      *> id: pb1615_literal_over_160_positions
      *> rules: [SR-8.3.3.2.3-1]
      *> accept: [2014, 2023]
      *> portable: unverified
      *> constructs: [literal-length-8191-2014]
      *>---
      *> kb/Work PB1615 - 8.3.3.2.3 1): "The length of an alphanumeric
      *> literal, excluding the separators that delimit the literal,
      *> shall be less than or equal to 8,191 alphanumeric character
      *> positions" (cite.py --check OK 1)). A 200-position literal is
      *> inside that bound, and legal from COBOL-2014 (constructs row
      *> literal-length-8191-2014, VCR row 7.43, derived: the bound is
      *> 160 below 2014). The twin below 2014 is
      *> pb1615-literal-above-160-below-2014 (COBOL0814).
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   The literal is 100 "A" then 100 "B", moved to the 200-
      *>   position item W. Position 100 is the last "A" and 101 the
      *>   first "B", so W(100:2) is AB; position 200 is the last "B".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1615L200.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(200).
       PROCEDURE DIVISION.
           MOVE "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABBBBBBBBBBBBBBB
      -    "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB
      -    "BBBBBBBBBBBBBBBBBBBBBBBBB" TO W.
           DISPLAY "[" W(100:2) "]"
           DISPLAY "[" W(200:1) "]"
           GOBACK.
       END PROGRAM PB1615L200.
      *>--- test
      *> id: l1c01_alnum_literal_characters
      *> rules: [SR-8.3.3.2.3-2, SR-8.3.3.2.3-4]
      *> accept: [85, 2002]
      *> portable: unverified
      *>---
      *> ISO §2023:8.3.3.2.3 SR2 and r4 — format 1 literal content: any
      *> source character; the doubled delimiter is the opener's own
      *> THE RULES:
      *>   cite.py --check 8.3.3.2.3 "Character-1 may be any character
      *>     in the coded character set that the implementor has chosen
      *>     for source code representation" -> OK §2023:8.3.3.2.3 SR2
      *>   cite.py --check 8.3.3.2.3 "The two contiguous quotation
      *>     symbols used to represent a single quotation symbol
      *>     character shall be in the same coded character set
      *>     representation as the opening quotation symbol"
      *>     -> OK §2023:8.3.3.2.3 SR4
      *>   cite.py --check 8.3.3.2.3 "Two contiguous quotation symbol
      *>     characters matching the quotation symbol used in the
      *>     opening delimiter represent a single occurrence"
      *>     -> OK §2023:8.3.3.2.3 SR3
      *>   cite.py --check 15.70.1 "The ORD function returns an integer
      *>     value that is the ordinal position of argument-1 in the
      *>     program collating sequence" -> OK §2023:15.70.1
      *> The source and compile-time alphanumeric set is UTF-16, one
      *> character per code unit; a native ordinal is the code unit + 1
      *> (docs/CONFORMANCE.md DOC-A.1-8). This file is UTF-8 source.
      *> DERIVATION of every .out line (r2):
      *>   "é中x" is three characters (U+00E9, U+4E2D, x) -> LEN-1=3
      *>   ORD(char 1) = 0xE9 + 1 = 234          -> ORD-E=  234
      *>   ORD(char 2) = 0x4E2D + 1 = 20014      -> ORD-CJK=20014
      *>   MOVE to X(3) and DISPLAY round-trips them       -> [é中x]
      *> (r3/r4): only the opener's own symbol, in its own
      *> representation, doubles. U+FF02 FULLWIDTH QUOTATION MARK is
      *> not that representation, so "A＂＂B" holds FOUR ordinary
      *> characters; an apostrophe pair inside a quote-delimited
      *> literal is not the opener's symbol either.
      *>   "A＂＂B": 4 chars                                -> LEN-FW=4
      *>     ORD(char 2) = 0xFF02 + 1 = 65283    -> ORD-FW=65283
      *>   "A""B": 3 chars, char 2 = '"'                   -> LEN-DQ=3
      *>     ORD(char 2) = 0x22 + 1 = 35         -> ORD-DQ=   35
      *>   "A''B": 4 chars                                 -> LEN-AP=4
      *> The apostrophe-delimited twin 'A''B' (3 chars) is a COBOL-2002
      *> literal (§2002:F.2 item 3) and is a leg of the 2002 golden
      *> 8.3.5-Separators/pb5160_apostrophe_quotation_symbol.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01Q.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC 9(5).
       01 L  PIC 9.
       01 X3 PIC X(3).
       01 X4 PIC X(4).
       01  L-E PIC X.
       01  R-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE L = FUNCTION LENGTH("é中x")
           MOVE L TO L-E
           DISPLAY "LEN-1=" L-E
           MOVE "é中x" TO X3
           COMPUTE R = FUNCTION ORD(X3(1:1))
           MOVE R TO R-E
           DISPLAY "ORD-E=" R-E
           COMPUTE R = FUNCTION ORD(X3(2:1))
           MOVE R TO R-E
           DISPLAY "ORD-CJK=" R-E
           DISPLAY "[" X3 "]"
           COMPUTE L = FUNCTION LENGTH("A＂＂B")
           MOVE L TO L-E
           DISPLAY "LEN-FW=" L-E
           MOVE "A＂＂B" TO X4
           COMPUTE R = FUNCTION ORD(X4(2:1))
           MOVE R TO R-E
           DISPLAY "ORD-FW=" R-E
           COMPUTE L = FUNCTION LENGTH("A""B")
           MOVE L TO L-E
           DISPLAY "LEN-DQ=" L-E
           MOVE "A""B" TO X3
           COMPUTE R = FUNCTION ORD(X3(2:1))
           MOVE R TO R-E
           DISPLAY "ORD-DQ=" R-E
           COMPUTE L = FUNCTION LENGTH("A''B")
           MOVE L TO L-E
           DISPLAY "LEN-AP=" L-E
           EXIT PROGRAM.
       END PROGRAM L1C01Q.
      *>--- test
      *> id: w73a-hex-literal-non-hex-digit
      *> rules: [SR-8.3.3.2.3-5]
      *> portable: unverified
      *>---
      *> kb/Work PB1394 - ISO 8.3.3.2.3 SR5: "Hex-character-sequence-1
      *>  shall be composed of hexadecimal digits". 8.3.5 rule 5 makes
      *>  X" an opening delimiter, so X"GG" can only be a malformed
      *>  hexadecimal literal. Before the fix the lexer's hex body
      *>  refused G, the literal re-lexed as the data-name X followed by
      *>  the literal "GG", and beside the item X below the program
      *>  compiled and printed ZZZGG. COBOL2630 at every edition with
      *>  the hexadecimal format (2002+).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGW73AHX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "ZZZ".
       PROCEDURE DIVISION.
           DISPLAY X"GG".
           STOP RUN.
      *>--- test
      *> id: pb1616-define-hex-odd
      *> rules: [SR-8.3.3.2.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB1616 - a compiler-directive operand's literal is
      *>   lexed apart from the compilation group, so the unit's
      *>   literal screen never saw it: X"414" as a >>DEFINE value was
      *>   accepted. ISO 8.3.3.2.3 SR6: "Each hex-character-sequence-1
      *>   shall consist of the number of hexadecimal digits that the
      *>   implementor has specified as the number of hexadecimal
      *>   digits that map to an alphanumeric character." Two digits
      *>   map to one (DOC-A.1-9), so three digits are refused with the
      *>   code the same literal draws in the program text,
      *>   COBOL1635.
      *>   cite.py --check 8.3.3.2.3 "Each hex-character-sequence-1
      *>     shall consist of the number of hexadecimal" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1616NHX.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE D AS X"414"
           STOP RUN.
      *>--- test
      *> id: pb1616-omitted-branch-hex-odd
      *> rules: [SR-8.3.3.2.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB1616 - the false path of an >>IF is part of the
      *>   initial source text, and ISO 7.2.1 requires its compiler
      *>   directives to be "syntactically correct in the initial
      *>   source text and library text". A literal that breaks its
      *>   own 8.3.3 rule is refused in an omitted branch as in a
      *>   compiled one: the screen is of the PARSED fragment, never
      *>   of the evaluated one.
      *>   cite.py --check 7.2.1 "shall be syntactically correct in
      *>     the initial source text and library text" -> OK
      *> ISO 8.3.3.2.3 SR6: X"414" has three digits where two map to
      *>   one character (COBOL1635).
      *>   cite.py --check 8.3.3.2.3 "Each hex-character-sequence-1
      *>     shall consist of the number of hexadecimal" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1616NOM.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF 1 = 2
       >>DEFINE D AS X"414"
       >>END-IF
           STOP RUN.
      *>--- test
      *> id: pb1393_hex_literal_positions
      *> rules: [SR-8.3.3.2.3-6, SR-8.3.3.5.3-5, DOC-A.1-9]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB1393 - a literal's own syntax rules (ISO 8.3.3.2.3
      *> SR1/SR6, 8.3.3.4.3 SR1, 8.3.3.5.3 SR1/SR5) are now asked of
      *> every literal TOKEN by one pass, and the keyword-omitted
      *> intrinsic argument is screened as its SUBSCRIPT-mode token -
      *> which needed a new SUB_HEXLIT twin for X"...". This golden pins
      *> that the WELL-FORMED literals at the newly screened positions
      *> keep their values:
      *>   LENGTH(X"4142")      = 2  (8.3.3.2.4: two digits per
      *>                              alphanumeric character)
      *>   LENGTH(NX"00410042") = 2  (8.3.3.5.4 GR4: four digits per
      *>                              national character, D-N1)
      *>   "Z" & X"41"          = ZA (8.8.3.3 GR2), padded to X(4)
      *>   VALUE ALL "A" & X"42"     = ABAB (8.3.3.6.3 SR2 literal-1 is
      *>                              the concatenation "AB"; 8.3.3.6.4
      *>                              repeats it to the item's length)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1393HEXPOS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC 9(4).
       01 W PIC X(4).
       01 V PIC X(4) VALUE ALL "A" & X"42".
       PROCEDURE DIVISION.
       MAIN.
           MOVE LENGTH(X"4142") TO L.
           DISPLAY "X=" L.
           MOVE LENGTH(NX"00410042") TO L.
           DISPLAY "NX=" L.
           MOVE "Z" & X"41" TO W.
           DISPLAY "C=[" W "]".
           DISPLAY "V=[" V "]".
           GOBACK.
       END PROGRAM PB1393HEXPOS.
