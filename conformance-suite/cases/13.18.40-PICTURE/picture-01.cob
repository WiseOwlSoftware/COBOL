      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4233-picture-clause-without-character-string
      *> rules: [FMT-13.18.40.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4233 - ISO 13.18.40.2 Format 1 prints PICTURE IS
      *> character-string-1, and character-string-1 is not in brackets,
      *> so the clause cannot be written without it (5.2.6.2 licenses
      *> omission only inside brackets). A period followed by a space is
      *> the separator period (8.3.5 3)), never a picture
      *> character-string, so the entry for WS-X below ends at its PIC
      *> with no character-string, and the next line (which begins with
      *> no level-number) is no part of it. Expected: the PICTURE clause
      *> is refused, naming the missing picture character-string, at
      *> every edition. It fails when the lexer reads past the period
      *> into the next line and takes X(3) as the picture: the program
      *> then compiled and ran as if WS-X were PIC X(3) VALUE 'ABC'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4233NOPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC.
           X(3) VALUE 'ABC'.
       PROCEDURE DIVISION.
           DISPLAY WS-X.
           STOP RUN.
      *>--- test
      *> id: pb4233_picture_string_then_separator_period
      *> rules: [FMT-13.18.40.2]
      *> accept: [85]
      *>---
      *> kb/Work PB4233 - the accepted twin of
      *> pb4233-picture-clause-without-character-string. ISO 13.18.40.2
      *> Format 1: PICTURE IS character-string-1. A period inside a
      *> picture character-string is an insertion symbol (13.18.40.5),
      *> while a period followed by a space is the separator period
      *> (8.3.5 3)), so each entry below ends at its period and its
      *> picture is the text before it. WS-C's picture 9.99 ends its
      *> line with the separator period, so the next line is a new
      *> entry, not more picture. Expected, by 14.9.25 MOVE to a
      *> numeric-edited item (13.18.40.5 4) period insertion) and to an
      *> alphanumeric item: 1.25, ABC, 3.50 and OK. It fails if the
      *> separator period is read as part of the picture (WS-C would
      *> take the next line's text) or if the insertion period ends the
      *> picture early.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4233PICOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9.99.
       01 WS-B PICTURE IS X(3).
       01 WS-C PIC 9.99.
       01 WS-D PIC X(2).
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE 1.25 TO WS-A.
           MOVE "ABC" TO WS-B.
           MOVE 3.5 TO WS-C.
           MOVE "OK" TO WS-D.
           DISPLAY WS-A.
           DISPLAY WS-B.
           DISPLAY WS-C.
           DISPLAY WS-D.
           EXIT PROGRAM.
       END PROGRAM PB4233PICOK.
      *>--- test
      *> id: pb5213-picture-is-written-three-times
      *> rules: [FMT-13.18.40.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5213 - ISO 13.18.40.2 Format 1 prints PICTURE IS
      *> character-string-1 (cite.py --check "§2023:13.18.40.2"
      *> "IS character-string-1 LOCALE" OK). After the one optional IS
      *> the second IS is character-string-1, and the third IS and
      *> X(4) follow a complete PICTURE clause where no clause of the
      *> entry begins, so the entry is refused at every edition at X,
      *> the first word no format of the entry admits there. It fails
      *> when the lexer skips every IS before the string: the program
      *> then compiled as PIC X(4) and displayed WXYZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5213THREE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC IS IS IS X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P1.
           DISPLAY A.
           STOP RUN.
      *>--- test
      *> id: pb5213-picture-is-written-twice
      *> rules: [FMT-13.18.40.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5213 - ISO 13.18.40.2 Format 1 prints PICTURE IS
      *> character-string-1 (cite.py --check "§2023:13.18.40.2"
      *> "IS character-string-1 LOCALE" OK): IS is an optional word the
      *> format prints once, so the word after the one IS is
      *> character-string-1. Here that word is a second IS, written on
      *> the next line, and IS holds no PICTURE symbol (I is none,
      *> 13.18.40.3 SR2), so the clause is refused at every edition,
      *> naming the character-string IS. It fails when the lexer skips
      *> every IS before the string: the second IS then vanished and
      *> the entry's next word became its picture.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5213TWICE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B PICTURE IS
               IS.
       PROCEDURE DIVISION.
       P1.
           DISPLAY B.
           STOP RUN.
      *>--- test
      *> id: pb5213_picture_is_written_once
      *> rules: [FMT-13.18.40.2]
      *> accept: [85]
      *>---
      *> kb/Work PB5213 - the accepted twin of
      *> pb5213-picture-is-written-twice. ISO 13.18.40.2 Format 1
      *> prints PICTURE IS character-string-1 (cite.py --check
      *> "§2023:13.18.40.2" "IS character-string-1 LOCALE" OK, the
      *> Format 2 line, which prints the same head): IS is optional
      *> and written once, anywhere a separator space may stand, a
      *> line end included. A writes PICTURE IS at the end of its line
      *> and the character-string on the next; B writes PIC IS and
      *> the string on one line; C writes no IS. Expected, from the
      *> VALUE clauses: A is WXYZ, B is 007 (PIC 9(3) VALUE 7), C is
      *> 5. It fails when IS, now the lexer's IS token, is not taken
      *> by the PICTURE clause on either line arrangement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5213ONCE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PICTURE IS
               X(4) VALUE "WXYZ".
       01  B PIC IS 9(3) VALUE 7.
       01  C PIC 9 VALUE 5.
       01  B-E PIC ZZ9.
       01  C-E PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE B TO B-E
           MOVE C TO C-E
           DISPLAY A "|" B-E "|" C-E.
           EXIT PROGRAM.
       END PROGRAM PB5213ONCE.
      *>--- test
      *> id: pb535_picture_category_size_85
      *> rules: [GR-13.18.40.4-3, GR-13.18.40.4-4, GR-13.18.40.4-6, GR-13.18.40.4-11]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6842: NOT PORTABLE. The test measures the displacement of storage by PICTURE category and size, and
      *> DISPLAYs a group holding a signed item whose operational sign is the implementor's (§1985:VI.5.12.4 GR4); no
      *> portable program observes the expected lines.
      *>
      *> kb/Work PB535 - ISO 1989:2023 13.18.40.4 GR4, MEASURED AS DISPLACEMENT. "The size in boolean
      *> positions or character positions of an elementary data item that has been defined with a PICTURE
      *> clause is determined by the number of symbols in character-string-1 that represent either boolean
      *> positions or character positions." GR14 names the three symbols that represent none - 'P' ("not
      *> counted in the size of the item"), 'V' ("not counted in the size of the item") and 'S' ("counted in
      *> the size of the item only when the subject of the entry is described with a SIGN clause with the
      *> SEPARATE phrase") - and says of every other symbol "is counted in the size of the item".
      *>
      *> Each group below is filled by ONE alphanumeric group MOVE and the group's LAST member is displayed,
      *> so what the golden reads is the DISPLACEMENT the preceding item causes: an item one position short
      *> of its picture shifts every following member, which is precisely the harm PB535 recorded when the
      *> alphanumeric arm counted a whitelist of the symbols it expected instead of GR4's symbols - PIC XX,XX
      *> sized 4 where GR4 gives 5, PIC XXCR sized 2 where GR4 gives 4. GR4 is a general rule of every
      *> edition from 1985 on, so 85 is the edition to pin it at.
      *>
      *> S01 AAAA is 4 (GR5 alphabetic; four 'A', each counted), so "ABCDEF" leaves "EF".
      *> S02 XXX9 is 4 (GR6 alphanumeric - at least one 'X'; 'X' and '9' both counted).
      *> S03 A9 is 2 (GR6's other leg - two DIFFERENT symbols from 'A', 'X', '9' and no 'X' at all).
      *> S04 XX0XX is 5 and S05 XX/XX is 5 (GR7 alphanumeric-edited; GR14 counts '0' and '/' as character
      *>     positions into which the zero and the slant are inserted during editing).
      *> S06 S999 is 3, NOT 4: no SIGN SEPARATE phrase is specified, so GR14 does not count the 'S'.
      *> S07 9(3)PP is 3: GR14's 'P' is "not counted in the size of the item, but each symbol 'P' is counted
      *>     in the maximum number of digit positions".
      *> S08 9V99 is 3: GR14's 'V' is not counted either.
      *> S09 999CR is 5: GR14's '+ - CR DB' entry counts EACH CHARACTER used in the symbol, so the two
      *>     characters of 'CR' are two character positions.
      *> S10 ZZ,ZZ9.99 is 9: every symbol of a numeric-edited mask is a character position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB535SZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-S01.
          05 S01 PIC AAAA.
          05 T01 PIC XX.
       01 G-S02.
          05 S02 PIC XXX9.
          05 T02 PIC XX.
       01 G-S03.
          05 S03 PIC A9.
          05 T03 PIC XX.
       01 G-S04.
          05 S04 PIC XX0XX.
          05 T04 PIC XX.
       01 G-S05.
          05 S05 PIC XX/XX.
          05 T05 PIC XX.
       01 G-S06.
          05 S06 PIC S999.
          05 T06 PIC XX.
       01 G-S07.
          05 S07 PIC 9(3)PP.
          05 T07 PIC XX.
       01 G-S08.
          05 S08 PIC 9V99.
          05 T08 PIC XX.
       01 G-S09.
          05 S09 PIC 999CR.
          05 T09 PIC XX.
       01 G-S10.
          05 S10 PIC ZZ,ZZ9.99.
          05 T10 PIC XX.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE "ABCDEFGHIJK" TO G-S01
           MOVE "ABCDEFGHIJK" TO G-S02
           MOVE "ABCDEFGHIJK" TO G-S03
           MOVE "ABCDEFGHIJK" TO G-S04
           MOVE "ABCDEFGHIJK" TO G-S05
           MOVE "ABCDEFGHIJK" TO G-S06
           MOVE "ABCDEFGHIJK" TO G-S07
           MOVE "ABCDEFGHIJK" TO G-S08
           MOVE "ABCDEFGHIJK" TO G-S09
           MOVE "ABCDEFGHIJK" TO G-S10
           DISPLAY "S01=[" G-S01 "] T01=[" T01 "]"
           DISPLAY "S02=[" G-S02 "] T02=[" T02 "]"
           DISPLAY "S03=[" G-S03 "] T03=[" T03 "]"
           DISPLAY "S04=[" G-S04 "] T04=[" T04 "]"
           DISPLAY "S05=[" G-S05 "] T05=[" T05 "]"
           DISPLAY "S06=[" G-S06 "] T06=[" T06 "]"
           DISPLAY "S07=[" G-S07 "] T07=[" T07 "]"
           DISPLAY "S08=[" G-S08 "] T08=[" T08 "]"
           DISPLAY "S09=[" G-S09 "] T09=[" T09 "]"
           DISPLAY "S10=[" G-S10 "] T10=[" T10 "]"
           EXIT PROGRAM.
       END PROGRAM PB535SZ.
      *>--- test
      *> id: l1_picture_alphabetic_only_a
      *> rules: [GR-13.18.40.4-5]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.40.4 GR5 PICTURE clause — "To define an item as
      *> alphabetic, character-string-1 shall contain only one or more
      *> occurrences of the symbol 'A'."
      *>   python scripts/spec/cite.py --check 13.18.40.4 "To define an
      *>   item as alphabetic, character-string-1 shall contain only
      *>   one or more occurrences of the symbol 'A'."
      *>   -> OK  §2023:13.18.40.4 GR5  (General rules)
      *>
      *> HOW A CATEGORY IS OBSERVED. GR5 assigns a CATEGORY, and the
      *> INITIALIZE statement selects its receiving operands BY
      *> category, so a category-named REPLACING phrase is a direct
      *> readout of the classification:
      *>   python scripts/spec/cite.py --check 14.9.20.4 "The REPLACING
      *>   phrase is specified and the category of the elementary data
      *>   item is one of the categories specified in the REPLACING
      *>   phrase"   -> OK  §2023:14.9.20.4 GR5c.1  [item 2.]
      *>   python scripts/spec/cite.py --check 14.9.20.4 "the
      *>   sending-operand is the literal-1 or identifier-2 associated
      *>   with the category specified in the REPLACING phrase."
      *>   -> OK  §2023:14.9.20.4 GR6  (General rules)  [b]
      *> An elementary item is a receiving operand of REPLACING
      *> ALPHABETIC exactly when its category is alphabetic, and then
      *> literal-1 is moved to it (§2023:14.9.20.4 GR4's implicit MOVE).
      *>
      *> ⛔ GR5 IS AN "ONLY" TEST AND BOTH HALVES ARE PINNED HERE.
      *>   G-A  PIC AAA  — three occurrences of 'A' and nothing else,
      *>                   so alphabetic: the "one or more" half.
      *>   G-S  PIC A    — a single occurrence, still alphabetic: the
      *>                   "one" boundary.
      *>   G-M  PIC AA9  — contains 'A' but NOT ONLY 'A', so it is NOT
      *>                   alphabetic; §2023:13.18.40.4 GR6 makes it
      *>                   alphanumeric ("a combination of symbols from
      *>                   the set 'A', 'X', and '9', that includes ...
      *>                   at least two different symbols from this
      *>                   set" — 'A' and '9').
      *>   G-X  PIC XXX  — alphanumeric by the same GR6 ("at least one
      *>                   symbol 'X'"), the control that carries no
      *>                   'A' at all.
      *> Line 1 (after REPLACING ALPHABETIC DATA BY "ZZZ") therefore
      *> reads A1=[ZZZ] S1=[Z] X1=[STU] M1=[VW7]: only the two
      *> all-'A' items are written, and G-S is one character so
      *> §2023:14.6.8.5 truncates "ZZZ" on the right to Z.
      *> Line 2 (after REPLACING ALPHANUMERIC DATA BY "###") reads
      *> A2=[ZZZ] S2=[Z] X2=[###] M2=[###]: the complement is written
      *> and the alphabetic items are untouched.
      *> The two lines together are what makes the test an ONLY test —
      *> an implementation that classified PIC AA9 as alphabetic would
      *> put ### into M on line 1, and one that classified PIC AAA as
      *> alphanumeric would overwrite A on line 2.
      *>
      *> §2023:14.9.20.3 SR4 is satisfied for both arms: Table 16 (§2023:14.9.25)
      *> gives Yes for an alphanumeric sending operand into both an
      *> alphabetic and an alphanumeric receiving operand, so both
      *> literals are valid MOVE senders for their category.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PALPH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 G-A PIC AAA.
          05 G-S PIC A.
          05 G-X PIC XXX.
          05 G-M PIC AA9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "PQR" TO G-A.
           MOVE "K" TO G-S.
           MOVE "STU" TO G-X.
           MOVE "VW7" TO G-M.
           INITIALIZE G REPLACING ALPHABETIC DATA BY "ZZZ".
           DISPLAY "A1=[" G-A "] S1=[" G-S "] X1=[" G-X
               "] M1=[" G-M "]".
           INITIALIZE G REPLACING ALPHANUMERIC DATA BY "###".
           DISPLAY "A2=[" G-A "] S2=[" G-S "] X2=[" G-X
               "] M2=[" G-M "]".
           GOBACK.
       END PROGRAM L1PALPH.
      *>--- test
      *> id: pb490_simple_insertion_strings_85
      *> rules: [GR-13.18.40.4-7, GR-13.18.40.5-1, GR-13.18.40.5-2, GR-13.18.40.5-3, GR-13.18.40.5-6, GR-13.18.40.5-7, 1985-GR-VI.5.9.5-1]
      *> accept: [85]
      *>---
      *> kb/Work PB490 - the SIMPLE INSERTION editing symbols are a SET, and every consumer of that
      *> set reads ONE definition. 13.18.40.5 rule 3: "the symbols 'B', '0', '/', ',' and, if literal=1
      *> is specified, character-1 are used as the simple insertion editing symbols". Rules 6 and 7
      *> spend that set again in identical words - "Any of the simple insertion editing symbols
      *> embedded in this string or to the immediate right of this string are part of the string" - so
      *> a '0' or a '/' embedded in a zero-suppression or floating string takes the replacement
      *> character and is a landing position for the floating character. Two of the four symbols had
      *> been dropped at two of the consumers, and the membership test (EMBEDDED or to the immediate
      *> RIGHT, never LEFT) was missing altogether.
      *>
      *> Every expected byte is rule 7 a) - "the corresponding replacement character is placed into any
      *> character position immediately preceding whichever of the following is encountered first: the
      *> first nonzero numeric character in the item; the first character position for which no zero
      *> suppression with replacement is specified; the decimal point position" - or rule 6 a), which
      *> puts "a single occurrence of the replacement character(s) ... into the character position(s)
      *> immediately preceding" those same three, "Any character positions preceding this (these)
      *> insertion character(s) will contain the space character".
      *>
      *> SL12  ZZ/ZZ  <- 12: the '/' is embedded in the 'Z' string, so it is part of the string and
      *>       every position left of the '1' takes the replacement character space => "   12".
      *> ZE12  ZZ0ZZ  <- 12: identically for '0' => "   12".
      *> BE12  ZZBZZ  <- 12, CO12 ZZ,ZZZ <- 12: the two that always worked, pinned here so the four
      *>       cannot part company again => "   12", "    12".
      *> ST12  **/**  <- 12: rule 7's other replacement character, the asterisk => "***12".
      *> SL00  ZZ/ZZ  <- 0, ST00 **/** <- 0: rule 7 b) - all the numeric character positions are
      *>       suppression symbols and the value is zero, so "all character positions of the item will
      *>       contain the character space" / "the character asterisk" => "     ", "*****".
      *> LD0   0ZZ9 <- 1, LDS /ZZ9 <- 1, LDC ,ZZ9 <- 1: EMBEDDED or to the immediate RIGHT, never to
      *>       the LEFT. A simple insertion symbol preceding the string is not part of it and keeps its
      *>       insertion character - 13.18.40.4 GR15 says the same from the VALIDATE side, "the
      *>       character zero if the symbol '0' is neither part of floating insertion editing nor of
      *>       zero suppression with replacement editing" - and 13.18.40.6 Table 10 admits the
      *>       placement ('B 0 /' and ',' both carry an 'x' against the left-of-point 'Z *' row).
      *>       => "0  1", "/  1", ",  1".
      *> PS5   ++/++9 <- 5 and -5: the '/' is part of the floating string, so the single sign
      *>       occurrence lands immediately preceding the first nonzero numeric character, every
      *>       position before it a space => "    +5", "    -5".
      *> PS123 ++/++9 <- 123: the same walk stops one position earlier, so the sign lands ON the
      *>       embedded insertion position => "  +123"; CS123 $$/$$9 <- 123 => "  $123".
      *> PZ5   ++0++9 <- 5 => "    +5"; CS5 $$/$$9 <- 5 => "    $5".
      *> MS5   --/--9 <- 5: Table 9 - a floating '-' renders the space character over a positive value,
      *>       so the landing position holds a space => "     5"; <- -5 => "    -5".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB490S1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SL       PIC ZZ/ZZ.
       01 ZE       PIC ZZ0ZZ.
       01 BE       PIC ZZBZZ.
       01 CO       PIC ZZ,ZZZ.
       01 ST       PIC **/**.
       01 LD0      PIC 0ZZ9.
       01 LDS      PIC /ZZ9.
       01 LDC      PIC ,ZZ9.
       01 PS       PIC ++/++9.
       01 PZ       PIC ++0++9.
       01 CS       PIC $$/$$9.
       01 MS       PIC --/--9.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE 12 TO SL ZE BE CO ST
           DISPLAY "SL12=[" SL "] ZE12=[" ZE "] BE12=[" BE "]"
           DISPLAY "CO12=[" CO "] ST12=[" ST "]"
           MOVE 0 TO SL ST
           DISPLAY "SL00=[" SL "] ST00=[" ST "]"
           MOVE 1 TO LD0 LDS LDC
           DISPLAY "LD0=[" LD0 "] LDS=[" LDS "] LDC=[" LDC "]"
           MOVE 5 TO PS PZ CS MS
           DISPLAY "PS5=[" PS "] PZ5=[" PZ "] CS5=[" CS "] MS5=[" MS "]"
           MOVE -5 TO PS MS
           DISPLAY "PSN5=[" PS "] MSN5=[" MS "]"
           MOVE 123 TO PS CS
           DISPLAY "PS123=[" PS "] CS123=[" CS "]"
           EXIT PROGRAM.
       END PROGRAM PB490S1.
      *>--- test
      *> id: pb527_picture_placement
      *> rules: [SR-13.18.40.3-1]
      *> accept: [85]
      *>---
      *> ISO 13.18.40.3 SR1 (ALL FORMATS, 85-era and unchanged in all four editions) — "The PICTURE clause may be
      *> specified only at the elementary level", read with 8.5.1.3.1 — "The most basic subdivisions of a record,
      *> that is, those not further subdivided, are called elementary items". The ONE test is the SUBORDINATE
      *> COUNT, and this program is the OVER-REJECTION guard for the screen that enforces it (kb/Work PB527):
      *> every entry below is legal source that the rule must leave alone, and each is a shape the screen could
      *> have mis-read if it had asked DataItem.IsElementary (which is defined as "has a PICTURE") instead.
      *>   G      — a group with no PICTURE, three levels deep; only the leaves carry one.
      *>   R      — a level-66 RENAMES entry: not a Format-1 entry at all (13.16.2 format 2), never PICTURE-bearing.
      *>   N-88   — a level-88 condition-name over a PICTURE-bearing conditional variable, whose PICTURE belongs
      *>            to the variable and not to the 88 (13.16.2 format 3); the 88 is a CHILD of a PICTURE-bearing
      *>            entry, so a screen keyed on "has children" alone would refuse its parent.
      *>   E      — an elementary 01 with a PICTURE and nothing subordinate: SR1's whole permitted population.
      *> Expected values are the declared widths; the point of the case is that it COMPILES.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB527PLACE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  G-SUB.
               10  A   PIC X(3).
               10  B   PIC 9(2).
           05  C       PIC X(4).
       66  R  RENAMES A THRU C.
       01  N           PIC 9(2) VALUE 07.
           88  N-88    VALUE 07.
       01  E           PIC X(5).
       01  LEN         PIC 9.
       01  LEN-E PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "QRS" TO A
           MOVE 42 TO B
           MOVE "WXYZ" TO C
           MOVE "HELLO" TO E
           COMPUTE LEN = FUNCTION LENGTH(G)
           MOVE LEN TO LEN-E
           DISPLAY "G=[" G "] L=" LEN-E
           COMPUTE LEN = FUNCTION LENGTH(R)
           MOVE LEN TO LEN-E
           DISPLAY "R=[" R "] L=" LEN-E
           DISPLAY "E=[" E "]"
           IF N-88 DISPLAY "N88=T" ELSE DISPLAY "N88=F" END-IF
           EXIT PROGRAM.
       END PROGRAM PB527PLACE.
      *>--- test
      *> id: pb528-picture-composition
      *> rules: [SR-13.18.40.3-12, SR-13.18.40.3-16, SR-13.18.40.3-17, SR-13.18.40.3-18, SR-13.18.40.3-19, SR-13.18.40.3-20, SR-13.18.40.3-21, SR-13.18.40.3-22, SR-13.18.40.3-24]
      *> portable: unverified
      *>---
      *> kb/Work PB528 - the COMPOSITION syntax rules of ISO 1989:2023 13.18.40.3. PictureAnalyzer's symbol
      *> loop tested MEMBERSHIP only, so every one of these compiled clean at all four editions and several
      *> RAN, producing an image no rule defines (PIC 99.99.99 turned 123456 into 56.00.00; PIC ZZ**9 rendered
      *> 7 as "  **7", two replacement characters in one item). Each entry below is COBOL1934, and each
      *> rule is a syntax rule of every edition from 1985 on, so all four reject.
      *>
      *> PB01  SR16 - "The symbol 'P' may appear only as a continuous string of 'P's in the leftmost or
      *>            rightmost digit positions in character-string-1": 9P9's P is at neither end.
      *> PB02  SR16 - two separate strings of 'P's are not "a continuous string".
      *> PB03  SR17 - "The symbol 'P' and the symbol '.' are mutually exclusive in character-string-1."
      *> PB04  SR18 - "The symbol 'S', if present, shall be the first symbol in character-string-1."
      *> PB05  SR18 - the same rule with 'S' last.
      *> PB06  SR19 - "the symbol 'V' shall either immediately precede the first symbol 'P' or immediately
      *>            follow the last symbol 'P'": in 9V9PP a '9' stands between the V and the P string.
      *> PB07  SR20 - "The symbol 'V' and the symbol '.' are mutually exclusive in character-string-1."
      *> PB08  SR21 - "The symbol 'Z' and the symbol '*' are mutually exclusive in character-string-1"; one item
      *>            has ONE replacement character (13.18.40.5 rule 7).
      *> PB09  SR22 - "Neither the symbol 'S' nor the symbol '*' shall be specified in character-string-1 when
      *>            the BLANK WHEN ZERO clause is specified for the subject of the entry" - the '*' leg.
      *> PB10  SR22 - the same rule's 'S' leg. This one was worse than silent: the BLANK WHEN ZERO promotion
      *>            required !signed, so the clause was DISCARDED and the item stayed pure numeric.
      *> PB11  SR24 - "For fixed insertion with editing sign control symbols, only one currency symbol and only
      *>            one editing sign control symbol may be used in character-string-1" - two signs. They are
      *>            not a floating string: 13.18.40.5 rule 6 needs the two occurrences ADJACENT but for the
      *>            simple insertion symbols, and three '9's stand between these.
      *> PB12  SR24 - the same rule's currency leg.
      *> PB13  SR12 b - "Each of the symbols from the set 'CR', 'DB', 'E', 'S', 'V' '.' may appear only once in
      *>            character-string-1" - two 'V'.
      *> PB14  SR12 b - three '.' (MOVE 123456 through this rendered 56.00.00).
      *> PB15  SR12 b - two 'CR' (NOTE 2: 'CR' is ONE symbol though it is two characters).
      *> PB16  SR12 a - "Character-string-1 shall contain: at least on[e] one of the symbols from the set 'A',
      *>            'N', 'X', 'Z', '1', '9', *', or at least two occurrences of one of the symbols from the
      *>            set character-1, 'x', '+', '-', and the currency symbol." BBB has neither, so it
      *>            describes no digit position and no character position at all.
      *> PB17  SR12 a - a single '+' is one occurrence, not two (PIC ++ is legal and is in the positive golden).
      *> PB18  SR23 - "The editing sign control symbols '+', '-', 'CR', and 'DB' are mutually exclusive in
      *>            character-string-1", the floating-point edited exception aside.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB528CMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PB01 PIC 9P9.
       01 PB02 PIC PP9PP.
       01 PB03 PIC PP99.99.
       01 PB04 PIC 9S9.
       01 PB05 PIC 999S.
       01 PB06 PIC 9V9PP.
       01 PB07 PIC 9V9.9.
       01 PB08 PIC ZZ**9.
       01 PB09 PIC ***9 BLANK WHEN ZERO.
       01 PB10 PIC S9(5) BLANK WHEN ZERO.
       01 PB11 PIC +999+.
       01 PB12 PIC $999$.
       01 PB13 PIC 9V9V9.
       01 PB14 PIC 99.99.99.
       01 PB15 PIC 999CRCR.
       01 PB16 PIC BBB.
       01 PB17 PIC +.
       01 PB18 PIC +999CR.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: pb528_picture_composition_comma_85
      *> rules: [SR-13.18.40.3-13]
      *> accept: [85]
      *>---
      *> kb/Work PB528 - the POSITIVE half of ISO 1989:2023 13.18.40.3 SR13, "When the DECIMAL-POINT IS COMMA
      *> clause is specified, the symbol comma is the decimal separator and the symbol period is the grouping
      *> separator. The rules for the symbol period apply to the symbol comma, and the rules for the symbol
      *> comma apply to the symbol period", and 13.18.40.6's "the precedence rules for the symbols comma and
      *> period are interchanged". The composition validator takes the two ROLES as a parameter rather than
      *> keeping a comma copy of every period rule, so this golden is what proves the parameter is actually
      *> read: every picture here has MORE THAN ONE PERIOD, which SR12 b forbids of the DECIMAL separator and
      *> permits of the GROUPING separator. Both are NIST shapes (NC107A, SM103A) - a validator that missed
      *> SR13 would reject them, which is why they are pinned here and not only in the NIST corpus.
      *>
      *> M01 9.999.999,99 with 1234567.89 - two grouping periods, one decimal comma. 13.18.40.5 rule 3 makes
      *>     the grouping separator a simple insertion => "1.234.567,89".
      *> M02 ZZ.ZZZ.ZZZ,99 with 1234.5 - rule 7 a suppresses the leading zero positions AND the grouping
      *>     separators embedded in the suppression string ("Any of the simple insertion editing symbols
      *>     embedded in this string or to the immediate right of this string are part of the string"), so
      *>     the first six positions blank and the run resumes at the first nonzero => "     1.234,50".
      *> M03 99,99 with 12.34 - the comma IS the decimal separator here => "12,34".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB528DPL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M01 PIC 9.999.999,99.
       01 M02 PIC ZZ.ZZZ.ZZZ,99.
       01 M03 PIC 99,99.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE 1234567,89 TO M01
           MOVE 1234,5 TO M02
           MOVE 12,34 TO M03
           DISPLAY "M01=[" M01 "]"
           DISPLAY "M02=[" M02 "]"
           DISPLAY "M03=[" M03 "]"
           EXIT PROGRAM.
       END PROGRAM PB528DPL.
      *>--- test
      *> id: pb5647-picture-long-s-no-currency
      *> rules: [SR-13.18.40.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5647 (review R1-3) - a PICTURE that writes LATIN SMALL LETTER LONG S (U+017F) with no currency clause.
      *> Below 2014 the case equivalence is between COBOL basic letters only (§2002:8.1.2.1 GR3), so U+017F is no lowercase S
      *> and no picture symbol: refused. From 2014 the invariant upper case S applies (S9 binds), so the program is
      *> refused at 85 and 2002 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5647N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC ſ9 VALUE -5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY N1
           STOP RUN.
