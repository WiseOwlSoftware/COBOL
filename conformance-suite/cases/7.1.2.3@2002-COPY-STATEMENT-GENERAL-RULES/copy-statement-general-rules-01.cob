      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-copy-replacing-match-items
      *> rules: [2002-GR-7.1.2.3-10]
      *> accept: [2002]
      *> files: [G2CRMI.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.3 GR10 - the matching items not exercised by
      *> g2-copy-replacing-text-word-literal (items a, b LEADING and
      *> TRAILING, c1 separator comma, c2, c4a, c4b, c5). The COPY statement stands
      *> inside a DISPLAY operand list, so the library text G2CRMI
      *> continues that list:
      *>   , K1 "|" X1, Y1 "|" "A"   &   "B" "|" "D" & "C" "|" 'L2'
      *>   "|" 'Q''R' "|" LX-LX "|" TX-TX "|" K5
      *>   >>DEFINE G2DV AS 1   (a compiler directive line)
      *>   K6 "]".
      *> Each leg, and why it can fail (K1="1" X1="x" Y1="y" K5="5"
      *> K6="6"):
      *>   , K1 - GR10a "The leftmost library text-word that is not a
      *>     separator comma or a separator semicolon is the first
      *>     text-word used for comparison"; the comma is copied and
      *>     ==K1== matches K1 -> k. Unmatched -> 1.
      *>   X1, Y1 - GR10c1 "Each occurrence of a separator comma,
      *>     semicolon, or space ... is considered to be a single space":
      *>     ==X1 Y1== matches -> m. Unmatched -> xy.
      *>   "A"   &   "B" / "D" & "C" - GR10c2 "Each operand and
      *>     operator of a concatenation expression is a separate
      *>     text-word" (the operator is spaced on both sides,
      *>     §2002:8.7.3): the three text-words match =="A" & "B"==
      *>     across the runs of spaces -> ab, and the single operand
      *>     "C" alone matches =="C"== -> "D" & "c" -> Dc. Unmatched ->
      *>     AB and DC.
      *>   'L2' - GR10c4a "The two representations of the quotation
      *>     symbol match": literal-3 "L2" matches the apostrophe form
      *>     -> r2. Unmatched -> L2.
      *>   'Q''R' - GR10c4b "two contiguous occurrences of the
      *>     character used as the quotation symbol in the opening
      *>     delimiter are treated as a single occurrence": its content
      *>     is Q'R and it matches =="Q'R"== -> qr. Unmatched -> Q'R.
      *>   LX-LX - GR10b "When the LEADING phrase is specified,
      *>     partial-word-1 matches ... starting with the leftmost
      *>     character position of a library text-word": LEADING ==LX==
      *>     BY ==LA== rewrites the leftmost LX only -> LA-LX = p.
      *>     Unmatched LX-LX = 0; every LX rewritten LA-LA = w.
      *>   TX-TX - GR10b "When the TRAILING phrase is specified ...
      *>     ending with the rightmost character position": TRAILING
      *>     ==TX== BY ==TB== -> TX-TB = q. Unmatched TX-TX = 0; every
      *>     TX rewritten TB-TB = w.
      *>   K5 / directive line / K6 - GR10c5 "Each occurrence of a
      *>     compiler directive line is treated as a single space":
      *>     ==K5 K6== matches across the >>DEFINE line -> kk.
      *>     Unmatched -> 56.
      *> EXPECTED: [k|m|ab|Dc|r2|qr|p|q|kk]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CPY16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K1 PIC X VALUE "1".
       01 X1 PIC X VALUE "x".
       01 Y1 PIC X VALUE "y".
       01 LX-LX PIC X VALUE "0".
       01 LA-LX PIC X VALUE "p".
       01 LA-LA PIC X VALUE "w".
       01 TX-TX PIC X VALUE "0".
       01 TX-TB PIC X VALUE "q".
       01 TB-TB PIC X VALUE "w".
       01 K5 PIC X VALUE "5".
       01 K6 PIC X VALUE "6".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "["
           COPY G2CRMI REPLACING ==K1== BY =="k"==
                ==X1 Y1== BY =="m"== =="A" & "B"== BY =="ab"==
                =="C"== BY =="c"==
                "L2" BY "r2" =="Q'R"== BY =="qr"==
                LEADING ==LX== BY ==LA== TRAILING ==TX== BY ==TB==
                ==K5 K6== BY =="kk"==.
           GOBACK.
       END PROGRAM G2CPY16.
      *>--- test
      *> id: g2-copy-replacing-over-nested-copy-refused
      *> rules: [2002-GR-7.1.2.3-11]
      *> files: [G2CBNEST.cpy, G2CBW.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.3 GR11 - "If the REPLACING phrase is specified, the
      *> library text shall not contain a COPY statement": the COPY
      *> below has the 2002 word-1 BY literal-4 REPLACING form, and
      *> G2CBNEST holds COPY G2CBW. Refused at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CPY13.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       OBJECT-COMPUTER. COMPUTER-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 0.
       01 AAA PIC X(3) VALUE "OLD".
       01 BBB PIC X(3) VALUE "NEW".
       PROCEDURE DIVISION.
       P1.
           COPY G2CBNEST REPLACING AAA BY "HELLO".
           STOP RUN.
      *>--- test
      *> id: g2-copy-resultant-spacing
      *> rules: [2002-GR-7.1.2.3-12]
      *> accept: [2002]
      *> files: [G2CRSP.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.3 GR12 - "When copying text-words into the
      *> resultant text, additional spaces may be introduced only
      *> between text-words where there already exists a space or where
      *> a space is assumed." Library text G2CRSP has no space between
      *> "(" / ")" and G2N or G2M, nor inside PFX-NAME / CNT-SFX, so the
      *> resultant text may have none there. Parentheses are separators
      *> in text manipulation (§2002:7.1.1.4), so G2N is its own
      *> text-word and matches. Legs:
      *>   G2N BY 3 - the 2002 word-1 BY literal-4 form, inside two
      *>     pictures: PIC X(3) and PIC 9(3). A space introduced next to
      *>     the 3 would end the picture character-string at "X(" (a
      *>     space is a separator), not a valid picture: no compile.
      *>   ==G2M== BY ==2== - pseudo-text, PIC X(2), the same way.
      *>   LEADING ==PFX-== BY ==G2P-== and TRAILING ==SFX== BY ==G2Q==
      *>     (§2002:7.1.2.3 GR10f "the library text-word is placed into
      *>     the resultant text with the matched characters either
      *>     replaced by partial-word-2"): a space at the joint would
      *>     split G2P-NAME / CNT-G2Q, and the references below would
      *>     name nothing.
      *> EXPECTED: A=[ABC] ("ABCDEFG" into X(3) keeps the leftmost
      *> three), B=007 (VALUE 7 in 9(3)), P=WXYZ, S=42, C=[XY] ("XYZ"
      *> into X(2)).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CPY15.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY G2CRSP REPLACING G2N BY 3 ==G2M== BY ==2==
                  LEADING ==PFX-== BY ==G2P-==
                  TRAILING ==SFX== BY ==G2Q==.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCDEFG" TO G2S-A
           DISPLAY "A=[" G2S-A "]"
           DISPLAY "B=" G2S-B
           DISPLAY "P=" G2P-NAME
           DISPLAY "S=" CNT-G2Q
           MOVE "XYZ" TO G2S-C
           DISPLAY "C=[" G2S-C "]"
           GOBACK.
       END PROGRAM G2CPY15.
      *>--- test
      *> id: pb5214-debugging-line-copy-nested-mode
      *> rules: [2002-GR-7.1.2.3-13]
      *> accept: [2002]
      *> files: [PB5214-DL1.cpy, PB5214-NEST.cpy]
      *>---
      *> §2002:7.1.2.3 GR13: text introduced by a COPY statement that begins
      *> on a debugging line appears on debugging lines, the text of a COPY
      *> statement nested in the library text included. With WITH DEBUGGING
      *> MODE the debugging lines are compiled, so the outer and the nested
      *> library text both run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5214D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1 WITH DEBUGGING MODE.
       OBJECT-COMPUTER. COMPUTER-1.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "START".
      D    COPY PB5214-NEST.
           DISPLAY "END".
           GOBACK.
       END PROGRAM PB5214D.
      *>--- test
      *> id: pb5214-debugging-line-copy-nested-no-mode
      *> rules: [2002-GR-7.1.2.3-13]
      *> accept: [2002]
      *> files: [PB5214-DL1.cpy, PB5214-NEST.cpy]
      *>---
      *> §2002:7.1.2.3 GR13: text introduced by a COPY statement that begins
      *> on a debugging line appears on debugging lines, the text of a COPY
      *> statement nested in the library text included (COBOL-85 forbids
      *> the nesting, §1985:XII.2.4 GR12). Without WITH DEBUGGING MODE the
      *> debugging lines are comment lines: only START and END print.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5214C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       OBJECT-COMPUTER. COMPUTER-1.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "START".
      D    COPY PB5214-NEST.
           DISPLAY "END".
           GOBACK.
       END PROGRAM PB5214C.
      *>--- test
      *> id: g2-copy-recursive-refused
      *> rules: [2002-GR-7.1.2.3-14]
      *> files: [G2CBREC.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.3 GR14 - "The library text being copied shall not
      *> cause the processing of a COPY statement that directly or
      *> indirectly copies itself": G2CBREC holds COPY G2CBREC. Refused
      *> at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CPY14.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       OBJECT-COMPUTER. COMPUTER-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 0.
       01 AAA PIC X(3) VALUE "OLD".
       01 BBB PIC X(3) VALUE "NEW".
       PROCEDURE DIVISION.
       P1.
           COPY G2CBREC.
           STOP RUN.
      *>--- test
      *> id: g2-copy-replacing-word-and-nesting-mode
      *> rules: [2002-GR-7.1.2.3-6, 2002-GR-7.1.2.3-7, 2002-GR-7.1.2.3-11, 2002-GR-7.1.2.3-14]
      *> accept: [2002]
      *> files: [G2CBW.cpy, G2CBLIT.cpy, G2CBDBG.cpy, G2CBDNEST.cpy, G2CBIN.cpy, G2CBN1.cpy, G2CBN2.cpy, G2CBN3.cpy, G2CBN4.cpy, G2CBN5.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.3 GR6 - the library text is copied "logically
      *> replacing the entire COPY statement beginning with the reserved
      *> word COPY and ending with the separator period, inclusive": the
      *> 2002 word-1 BY literal-4 form COPY G2CBW REPLACING AAA BY
      *> "HELLO". leaves only G2CBW's DISPLAY AAA. with AAA replaced
      *> (HELLO). Left- over REPLACING words or period fail the compile.
      *> §2002:7.1.2.3 GR11 - "If the REPLACING phrase is specified, the
      *> library text shall not contain a COPY statement": G2CBLIT holds
      *> the word COPY only inside an alphanumeric literal, which is no
      *> COPY statement, so the REPLACING COPY is accepted and prints
      *> COPY G2CBW.-HELLO (the literal unchanged, AAA replaced).
      *> §2002:7.1.2.3 GR7 - "If the REPLACING phrase is not specified,
      *> the library text is included in the resultant text unchanged":
      *> G2CBDBG's D line stays a debugging line, compiled WITH
      *> DEBUGGING MODE (ALWAYS, DEBUGLINE). A dropped D line loses
      *> DEBUGLINE. §2002:7.1.2.3 GR14 - "the library text may contain a
      *> COPY statement that does not include a REPLACING phrase"; "The
      *> implementation shall support nesting of at least 5 levels,
      *> including the first COPY statement in the sequence":
      *> G2CBDNEST's nested COPY sits on a D line and is processed
      *> before the line becomes a comment or is compiled (§2002:6.2.7),
      *> here compiled (OUTER, INNER); COPY G2CBN1 is level 1 and
      *> G2CBN4's COPY G2CBN5 level 5 (LEVEL-1 .. LEVEL-5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CPY11.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1 WITH DEBUGGING MODE.
       OBJECT-COMPUTER. COMPUTER-1.
       PROCEDURE DIVISION.
       P1.
           COPY G2CBW REPLACING AAA BY "HELLO".
           COPY G2CBLIT REPLACING AAA BY "-HELLO".
           COPY G2CBDBG.
           COPY G2CBDNEST.
           COPY G2CBN1.
           GOBACK.
       END PROGRAM G2CPY11.
      *>--- test
      *> id: g2-copy-debugging-line-library-no-mode
      *> rules: [2002-GR-7.1.2.3-7, 2002-GR-7.1.2.3-14]
      *> accept: [2002]
      *> files: [G2CBDBG.cpy, G2CBDNEST.cpy, G2CBIN.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.3 GR7 - "If the REPLACING phrase is not specified,
      *> the library text is included in the resultant text unchanged":
      *> G2CBDBG's D line stays a debugging line, and without WITH
      *> DEBUGGING MODE §2002:6.2.7 makes it a comment "After all COPY
      *> and REPLACE statements have been processed": ALWAYS prints,
      *> DEBUGLINE does not. §2002:7.1.2.3 GR14 - "the library text may
      *> contain a COPY statement that does not include a REPLACING
      *> phrase": G2CBDNEST's COPY G2CBIN is on a D line; its text lands
      *> on debugging lines (§2002:7.1.2.3 GR13), which become comments:
      *> OUTER prints, INNER does not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CPY12.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       OBJECT-COMPUTER. COMPUTER-1.
       PROCEDURE DIVISION.
       P1.
           COPY G2CBDBG.
           COPY G2CBDNEST.
           DISPLAY "END".
           GOBACK.
       END PROGRAM G2CPY12.
      *>--- test
      *> id: g2-copy-replacing-text-word-literal
      *> rules: [2002-GR-7.1.2.3-8, 2002-GR-7.1.2.3-9, 2002-GR-7.1.2.3-10]
      *> accept: [2002]
      *> files: [G2CRTW.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.3 GR8 - "Each matched occurrence of pseudo-text-1,
      *> text-1, word-1, literal-3, or partial-word-1 in the library
      *> text is replaced" by the corresponding BY operand. §2002:7.1.2.3
      *> GR9 - "text-1, word-1, and literal-3 are treated as pseudo-text
      *> containing only text-1, word-1, or literal-3". §2002:7.1.2.3
      *> GR10 - the comparison cycle. The text-1, word-1 and literal-3
      *> operands exist in the 2002 format only. Library text G2CRTW:
      *>   DISPLAY "[" T (1) T(2) T ( I + 1 ) "|" xxw XXW-2
      *>     "|" "L1" "l1" "|" A1   OF G1, "]".
      *> Each leg, and why it can fail (TT = "abc", T OCCURS 3):
      *>   T (1) - text-1 T(1) is the text-words T ( 1 ) (parentheses
      *>     are separators in text manipulation, §2002:7.1.1.4; GR10c
      *>     "Each sequence of one or more space separators is
      *>     considered to be a single space"), so it matches; BY T(3)
      *>     -> c. Unmatched it would print a.
      *>   T(2) - matches no operand (GR10d tries each in turn), so
      *>     GR10e copies it -> b.
      *>   T ( I + 1 ) - text-1 T(I + 1) matches; BY T(1) -> a. The
      *>     earlier match of T(1) must not have rewritten its own
      *>     replacement (GR10f restarts after the matched words).
      *>   xxw - word-1 XXW matches by GR10c "each lowercase letter is
      *>     equivalent to its corresponding uppercase letter"; BY YYW
      *>     -> yw. XXW-2 is one text-word, not XXW (GR10b "equal,
      *>     character for character") -> x2.
      *>   "L1" - literal-3 matches; BY "R1" -> R1. "l1" does not: the
      *>     case equivalence of GR10c excepts literal content -> l1.
      *>   A1   OF G1, - text-1 A1 OF G1 matches across the run of
      *>     spaces (GR10c); BY A1 IN G2 -> h. Unmatched -> g.
      *> EXPECTED: [cba|ywx2|R1l1|h]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CPY17.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT VALUE "abc".
          05 T PIC X OCCURS 3.
       01 I PIC 9 VALUE 1.
       01 XXW PIC X(2) VALUE "xw".
       01 YYW PIC X(2) VALUE "yw".
       01 XXW-2 PIC X(2) VALUE "x2".
       01 G1.
          05 A1 PIC X VALUE "g".
       01 G2.
          05 A1 PIC X VALUE "h".
       PROCEDURE DIVISION.
       P1.
           COPY G2CRTW REPLACING T(1) BY T(3)
                T(I + 1) BY T(1) XXW BY YYW "L1" BY "R1"
                A1 OF G1 BY A1 IN G2.
           GOBACK.
       END PROGRAM G2CPY17.
      *>--- test
      *> id: g2-copy-debugging-pseudo-text-mode
      *> rules: [2002-SR-7.1.2.2-12, 2002-GR-7.1.2.3-10, 2002-GR-7.1.2.3-13]
      *> accept: [2002]
      *> files: [G2CRD1.cpy, G2CRD2.cpy, G2CRD3.cpy, G2CRD4.cpy]
      *> portable: unverified
      *>---
      *> Compiled WITH DEBUGGING MODE; its twin is the same program
      *> compiled the other way, and only the PAIR shows which lines the
      *> resultant text puts on debugging lines (a debugging line is
      *> compiled WITH DEBUGGING MODE and is a comment without it,
      *> §2002:6.2.7). The fixed D indicator and the clause are obsolete
      *> at 2002 (warning COBOL0903, which does not fail the case).
      *> §2002:7.1.2.2 SR12 - "Pseudo-text-1 and pseudo-text-2 may
      *> contain debugging lines": both forms below are ACCEPTED.
      *> COPY 1 - pseudo-text-1 =="P1" / D "Q1"== spans a D line.
      *>   §2002:7.1.2.3 GR10c "A debugging indicator shall be treated
      *>   as if it did not appear in the line. Text-words within a
      *>   debugging line participate in the matching": it matches the
      *>   library's "P1" "Q1" in either mode. S1 and T1 stand on that
      *>   D line physically, yet no case of GR13 puts them on a
      *>   debugging line: the D line begins inside pseudo-text-1,
      *>   before pseudo-text-2's opening delimiter, so it is not within
      *>   pseudo-text-2 (§2002:7.1.2.2 SR12 "A debugging line is
      *>   specified within pseudo-text if the debugging line begins
      *>   after the opening pseudo-text delimiter"); the first library
      *>   text-word replaced, "P1", is on no debugging line; and the
      *>   COPY statement does not begin on one -> S1T1Z1 in BOTH modes.
      *>   A matcher that dropped the D line's words would print S1Q1Z1
      *>   or no match P1Q1Z1.
      *> COPY 2 - pseudo-text-2 =="S2" / D "T2"==. §2002:7.1.2.3 GR13
      *>   "only those text-words that are specified on debugging lines
      *>   where the debugging line is within pseudo-text-2 appear on
      *>   debugging lines": T2 alone is on a debugging line ->
      *>   P2S2T2Z2 with the mode, P2S2Z2 without.
      *> COPY 3 - library text whose second line is a D line. GR13 "the
      *>   text-word being introduced appears on a debugging line in
      *>   library text" -> N3 and D3 with the mode, N3 alone without.
      *> COPY 4 - BY text over a library word on a D line. GR10c lets
      *>   the D line's "P4" match ==P4==; GR13 "When a text-word
      *>   specified in the BY phrase is introduced, it appears on a
      *>   debugging line if the first library text-word being replaced
      *>   is specified on a debugging line" -> S4 T4 on a debugging
      *>   line: A4S4T4Z4 with the mode, A4Z4 without.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CPY18.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1 WITH DEBUGGING MODE.
       OBJECT-COMPUTER. COMPUTER-1.
       PROCEDURE DIVISION.
       P1.
           COPY G2CRD1 REPLACING =="P1"
      D    "Q1"== BY =="S1" "T1"==.
           COPY G2CRD2 REPLACING =="Q2"== BY
           =="S2"
      D    "T2"==.
           COPY G2CRD3.
           COPY G2CRD4 REPLACING =="P4"== BY =="S4" "T4"==.
           GOBACK.
       END PROGRAM G2CPY18.
      *>--- test
      *> id: g2-copy-debugging-pseudo-text-no-mode
      *> rules: [2002-SR-7.1.2.2-12, 2002-GR-7.1.2.3-10, 2002-GR-7.1.2.3-13]
      *> accept: [2002]
      *> files: [G2CRD1.cpy, G2CRD2.cpy, G2CRD3.cpy, G2CRD4.cpy]
      *> portable: unverified
      *>---
      *> Compiled WITHOUT DEBUGGING MODE; its twin is the same program
      *> compiled the other way, and only the PAIR shows which lines the
      *> resultant text puts on debugging lines (a debugging line is
      *> compiled WITH DEBUGGING MODE and is a comment without it,
      *> §2002:6.2.7). The fixed D indicator and the clause are obsolete
      *> at 2002 (warning COBOL0903, which does not fail the case).
      *> §2002:7.1.2.2 SR12 - "Pseudo-text-1 and pseudo-text-2 may
      *> contain debugging lines": both forms below are ACCEPTED.
      *> COPY 1 - pseudo-text-1 =="P1" / D "Q1"== spans a D line.
      *>   §2002:7.1.2.3 GR10c "A debugging indicator shall be treated
      *>   as if it did not appear in the line. Text-words within a
      *>   debugging line participate in the matching": it matches the
      *>   library's "P1" "Q1" in either mode. S1 and T1 stand on that
      *>   D line physically, yet no case of GR13 puts them on a
      *>   debugging line: the D line begins inside pseudo-text-1,
      *>   before pseudo-text-2's opening delimiter, so it is not within
      *>   pseudo-text-2 (§2002:7.1.2.2 SR12 "A debugging line is
      *>   specified within pseudo-text if the debugging line begins
      *>   after the opening pseudo-text delimiter"); the first library
      *>   text-word replaced, "P1", is on no debugging line; and the
      *>   COPY statement does not begin on one -> S1T1Z1 in BOTH modes.
      *>   A matcher that dropped the D line's words would print S1Q1Z1
      *>   or no match P1Q1Z1.
      *> COPY 2 - pseudo-text-2 =="S2" / D "T2"==. §2002:7.1.2.3 GR13
      *>   "only those text-words that are specified on debugging lines
      *>   where the debugging line is within pseudo-text-2 appear on
      *>   debugging lines": T2 alone is on a debugging line ->
      *>   P2S2T2Z2 with the mode, P2S2Z2 without.
      *> COPY 3 - library text whose second line is a D line. GR13 "the
      *>   text-word being introduced appears on a debugging line in
      *>   library text" -> N3 and D3 with the mode, N3 alone without.
      *> COPY 4 - BY text over a library word on a D line. GR10c lets
      *>   the D line's "P4" match ==P4==; GR13 "When a text-word
      *>   specified in the BY phrase is introduced, it appears on a
      *>   debugging line if the first library text-word being replaced
      *>   is specified on a debugging line" -> S4 T4 on a debugging
      *>   line: A4S4T4Z4 with the mode, A4Z4 without.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CPY19.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       OBJECT-COMPUTER. COMPUTER-1.
       PROCEDURE DIVISION.
       P1.
           COPY G2CRD1 REPLACING =="P1"
      D    "Q1"== BY =="S1" "T1"==.
           COPY G2CRD2 REPLACING =="Q2"== BY
           =="S2"
      D    "T2"==.
           COPY G2CRD3.
           COPY G2CRD4 REPLACING =="P4"== BY =="S4" "T4"==.
           GOBACK.
       END PROGRAM G2CPY19.
