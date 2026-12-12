*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb490-picture-editing-at-85
*> rules: [GR-13.18.40.4-7]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.40.2 Format 1 / 13.18.40.5 - the PICTURE EDITING phrase is a COBOL-2023
*> introduction (Annex E.3.3 item 19), so below 2023 the version-conformance pass rejects it
*> (COBOL0900). The companion POSITIVE golden is 2023/pb490_editing_simple_insertion, which pins the
*> phrase's rendering: an IS-form character-1 is one of the simple insertion editing symbols (rule 3)
*> and a FOR-form one is fixed insertion (rule 5). This fixture's only non-85 construct is the phrase
*> itself.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB490GATE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NIS PIC ZT9 EDITING T IS ":".
PROCEDURE DIVISION.
MAIN.
    MOVE 5 TO NIS
    STOP RUN.
*>--- test
*> id: pb490_editing_simple_insertion
*> rules: [GR-13.18.40.4-7, GR-13.18.40.5-1, GR-13.18.40.5-2, GR-13.18.40.5-3, GR-13.18.40.5-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB490 - a PICTURE EDITING character-1 in the IS form is one of the SIMPLE INSERTION
      *> editing symbols (13.18.40.5 rule 3: "the symbols 'B', '0', '/', ',' and, if literal=1 is
      *> specified, character-1 are used as the simple insertion editing symbols"), so it joins any
      *> zero-suppression or floating string it is embedded in or immediately right of (rules 6 and 7:
      *> "Any of the simple insertion editing symbols embedded in this string or to the immediate right
      *> of this string are part of the string"). The FOR form does NOT: rule 5 makes character-1 a
      *> FIXED insertion symbol - "When character-1 is used, and is not a simple insertion character,
      *> it represents literal-2, or literal-3 as the insertion characters" - and 13.18.40.3 SR12 is
      *> what separates the two forms, "If literal-1 is specified, character-1 is a fixed editing sign
      *> control symbol. If the FOR phrase is specified, character-1 is an extended editing sign
      *> control symbol". The two phrases here render the SAME character ':' for either sign, so only
      *> the FORM tells them apart - which is why the resolved rule carries it.
      *>
      *> NIS  ZT9 EDITING T IS ":" <- 5: the ':' is immediately right of the 'Z' string, so it is
      *>      part of it, and rule 7 a) replaces every position preceding the first character position
      *>      for which no zero suppression is specified (the '9') => "  5".
      *> NFOR UZ9 EDITING U FOR NEGATIVE IS ":" POSITIVE IS ":" <- 5: FIXED insertion, not part of
      *>      the string, and at the LEFT END where a fixed insertion symbol may stand (13.18.40.6: an
      *>      extended editing sign control symbol "has the same precedence as the 'cs' symbol in the column
      *>      and row of non-floating insertion symbols", so the mid-string spelling ZU9 is COBOL1935 -
      *>      kb/Work PB855); the ':' stands and the 'Z' after it suppresses => ": 5".
      *> NFL  ++T++9 EDITING T IS ":" <- 5: embedded in the FLOATING string, so rule 6 a) lands the
      *>      single '+' immediately preceding the first nonzero numeric character, every position
      *>      before it a space => "    +5".
      *> AE   XXTXX EDITING T IS ":" <- "ABCD": 13.18.40.4 GR7 admits character-1 as an
      *>      alphanumeric-edited constituent ("at least one symbol 'A' or one symbol 'X', and at least
      *>      one instance of character-1 or one of the symbols from the set 'B', '0', '/'"), Table 7
      *>      gives the category SIMPLE INSERTION, and rule 3 puts "the insertion character occupying
      *>      the same character position in the edited item as the associated symbol occupies in
      *>      character-string-1" => "AB:CD" (the mask LETTER 'T' is not an insertion character).
      *> AE2  XX/XX <- "ABCD": the fixed-symbol sibling of the same rule => "AB/CD".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB490EDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NIS      PIC ZT9 EDITING T IS ":".
       01 NFOR     PIC UZ9 EDITING U FOR NEGATIVE IS ":"
                                          POSITIVE IS ":".
       01 NFL      PIC ++T++9 EDITING T IS ":".
       01 AE       PIC XXTXX EDITING T IS ":".
       01 AE2      PIC XX/XX.
       PROCEDURE DIVISION.
           MOVE 5 TO NIS NFOR NFL
           MOVE "ABCD" TO AE
           MOVE "ABCD" TO AE2
           DISPLAY "NIS=[" NIS "] NFOR=[" NFOR "] NFL=[" NFL "]"
           DISPLAY "AE=[" AE "] AE2=[" AE2 "]"
           GOBACK.
END PROGRAM PB490EDT.
*>--- test
*> id: pb646-national-form-numeric-at-85
*> rules: [GR-13.18.40.4-8, SR-13.18.60.3-12]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.60.3 SR12 - the NATIONAL-FORM shapes (a numeric, numeric-edited or boolean
*> PICTURE under USAGE NATIONAL) are national data, and national data is a COBOL-2002 introduction
*> (construct registry row national-data-2002), so below 2002 the version-conformance pass rejects
*> each declaration with COBOL0900 naming COBOL-2002. The companion POSITIVE goldens are
*> conformance:{2002,2014,2023}/pb646_national_form_numeric.
*> The gate keys on the RESOLVED usage, not only on the written keyword, so the GROUP-INHERITED
*> spelling below (13.18.60.4 GR1) is rejected exactly as the written one is - kb/Work PB646.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB646G85.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N9 PIC 9(3) USAGE NATIONAL.
01 W-NE PIC ZZ9 USAGE NATIONAL.
01 W-NB PIC 1(4) USAGE NATIONAL.
01 W-GG USAGE NATIONAL.
   05 W-GL PIC 9(3).
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb6177-picture-floating-extended-after-digit
*> rules: [GR-13.18.40.5-6, SR-13.18.40.3-2]
*> portable: unverified
*>---
      *> kb/Work PB6177 - ISO 1989:2023 13.18.40.5 GR6: the floating insertion symbols are the currency symbol, the
      *> extended editing sign control symbols and the fixed '+' and '-'; a floating string stands for "the leading
      *> numeric character positions to the left of the decimal point position", and the floating result ends at
      *> "the first character position for which no floating insertion editing is specified". 13.18.40.6 Table 10
      *> leaves blank the cell that has a digit position precede a floating insertion symbol, which refuses
      *> 99++ and 99$$ (SR2). A floating string of an extended symbol is a floating insertion string as they are,
      *> so a digit position before it is the same prohibition:
      *> PE01 99LL   - the LL after the digits is a floating string no leading position reaches. Before
      *>               kb/Work PB6177 it bound clean and MOVE -5 dropped the sign.
      *> PE02 ZZLL9  - the same with zero-suppression positions before the string.
      *> COBOL1935, 2023 only (the EDITING phrase is a COBOL-2023 introduction, Annex E.3.3 item 19).
      *> The positive sibling pb6177_picture_floating_extended_after_insertion_2023 holds the shape GR6 admits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6177NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PE01 PIC 99LL EDITING L FOR NEGATIVE IS "-".
       01 PE02 PIC ZZLL9 EDITING L FOR NEGATIVE IS "-".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb6177_picture_floating_extended_after_insertion_2023
*> rules: [GR-13.18.40.5-6, SR-13.18.40.3-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB6177 - the shape ISO 1989:2023 13.18.40.5 GR6 admits beside the refused
      *> negative/pb6177-picture-floating-extended-after-digit: a floating string of an extended editing sign
      *> control symbol that only a fixed insertion symbol precedes (SR12 b admits the currency symbol beside character-1; the floating insertion editing begins at
      *> the leading numeric character positions).
      *> P01 $LL99 with -5: the fixed currency symbol; the floating string LL is one sign position and one digit
      *>     position; the digit positions hold 005, the leading zero is replaced and the NEGATIVE literal
      *>     floats to its left => " -05", after the fixed "$" => "$ -05".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6177POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P01 PIC $LL99 EDITING L FOR NEGATIVE IS "-".
       PROCEDURE DIVISION.
           MOVE -5 TO P01
           DISPLAY "P01=[" P01 "]"
           GOBACK.
END PROGRAM PB6177POS.
*>--- test
*> id: pb6214-picture-floating-extended-beside-floating-currency
*> rules: [GR-13.18.40.5-6, SR-13.18.40.3-27]
*> portable: unverified
*>---
      *> kb/Work PB6214 - ISO 1989:2023 13.18.40.5 GR6 makes the currency symbol and the extended editing sign
      *> control symbols floating insertion symbols, and 13.18.40.3 SR27 admits ONE floating insertion string in
      *> character-string-1 (NOTE 5: +++$$$ is invalid). A floating string of an extended symbol beside a floating
      *> string of the currency symbol is two floating insertion strings, in either order:
      *> PE01 LL$$9 - the extended string first.
      *> PE02 $$LL9 - the currency string first.
      *> COBOL1934, 2023 only (the EDITING phrase is a COBOL-2023 introduction, Annex E.3.3 item 19).
      *> The fixed single currency symbol beside the extended string ($LL99) stays legal:
      *> pb6177_picture_floating_extended_after_insertion_2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6214NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PE01 PIC LL$$9 EDITING L FOR NEGATIVE IS "-".
       01 PE02 PIC $$LL9 EDITING L FOR NEGATIVE IS "-".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb568-editing-char1-quoted
*> rules: [SR-13.18.40.3-10, SR-13.18.40.3-11]
*> portable: unverified
*>---
      *> ISO 13.18.40.2 Format 1 writes character-1 BARE: `EDITING character-1 { IS literal-1 | FOR {
      *> NEGATIVE IS literal-2 | POSITIVE IS literal-3 } }`.  character-1 carries no quotation marks and is
      *> named character-1, exactly as character-string-1 is, while literal-1/-2/-3 are named as literals;
      *> 13.18.40.3 SR8 types it as "any basic letter in the COBOL character set", 13.18.40.4 GR14 and
      *> 13.18.40.5 rule 3 make it a PICTURE SYMBOL occurring in character-string-1, and SR9 - the rule that
      *> types the phrase's literals - enumerates only literal-1, literal-2 and literal-3.
      *> The grammar used to REQUIRE the quoted spelling, so every conforming EDITING phrase was a parse
      *> error and SR8/SR10/SR11 were reachable only through a spelling the standard does not define
      *> (kb/Work PB568).  The quoted form still parses so that it can be refused BY NAME.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB568EDITINGCHAR1QUOTED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-1 PIC 99T99 EDITING "T" IS ":".
       PROCEDURE DIVISION.
           DISPLAY "X".
           STOP RUN.
*>--- test
*> id: pb491_editing_variable_width
*> rules: [SR-13.18.40.3-10, SR-13.18.40.3-11, GR-13.18.40.4-12, GR-13.18.40.4-14, GR-13.18.40.5-5, GR-13.18.40.5-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB491 / PB568 - THE PICTURE EDITING PHRASE AS THE STANDARD WRITES AND RENDERS IT.
      *> Every expected image below is Annex D.24's own, or GR14's arithmetic; none is measured.
      *>
      *> SPELLING (PB568): the printed general format (13.18.40.2 Format 1, re-rendered from the canonical
      *>   PDF at printed page 441) is `EDITING character-1 { IS literal-1 | FOR { NEGATIVE IS literal-2 |
      *>   POSITIVE IS literal-3 } }` - character-1 is written BARE, with no quotation marks, exactly as
      *>   character-string-1 is, while literal-1/-2/-3 are named as literals. 13.18.40.3 SR8 types it as
      *>   "any basic letter in the COBOL character set"; 13.18.40.4 GR14 ("Character-1 in character-string-1
      *>   represents a character position") and 13.18.40.5 rule 3 make it a PICTURE SYMBOL.
      *>
      *> SIZE, 13.18.40.4 GR14 'es': "If character-1 is a simple insertion symbol or a fixed insertion symbol,
      *>   the size of literal-1 is counted in the size of the item. ... For extended editing sign control
      *>   symbols with fixed insertion, each occurrence of the character(s) specified in the associated literal
      *>   are counted in the size of the item. For floating inserting, one occurrence of literal-2 or
      *>   literal-3 is counted in the size of the item plus one character for each repetition of character-1."
      *>
      *> RENDER, 13.18.40.5 rule 5 (fixed insertion, Table 8) and rule 6 (floating insertion, Table 9). Rule 6's
      *>   first sentence is what makes a REPEATED character-1 a floating string: "The currency symbol, the
      *>   extended editing sign control symbols, if specified, and the fixed editing sign control symbols '+'
      *>   and '-' are used as the floating insertion symbols."
      *>
      *> SR12c supplies the unspecified side: "If only NEGATIVE is specified, the default character for the
      *>   unspecified phrase is the space character repeated the number of characters in literal-3."
      *>
      *> A  L999.99 with literal-2 "DEBIT " - D.24: "The statement 'MOVE -123.45 TO item' would result in
      *>    'DEBIT 123.45'" and "The statement 'MOVE 123.45 TO item' would result in 'bbbbbb123.45'". Size =
      *>    6 (literal-2, fixed insertion) + 6 ("999.99") = 12.
      *> B  LLLL9.99F with "(" and ")" - D.24: MOVE -123.45 gives 'b(123.45)'. Size = 1 + 3 (floating L:
      *>    one occurrence of literal-2 plus one character per repetition) + 4 ("9.99") + 1 (fixed F) = 9.
      *> C  LLLL9.99 with "DEBIT " - D.24 states the size outright for this shape: "would result in an item
      *>    size of 13 characters: 6 for the first 'L', 3 for the next three, and 4 for the numbers".
      *>    The floating literal lands immediately preceding the first nonzero numeric character (rule 6 a),
      *>    every position before it a space: one space, then 'DEBIT ', then '123.45'.
      *> D  XXTXX EDITING T IS "::" - the IS form is SIMPLE insertion (rule 3) and GR14 counts literal-1's
      *>    size at every occurrence: a 6-character alphanumeric-edited item rendering 'AB::CD'.
      *> E  NNTNN EDITING T IS N"::" - the national twin (GR10 admits character-1; SR9 requires the literals
      *>    to be national when character-string-1 contains 'N'). Size 2 + 2 + 2 = 6.
      *> F  999L EDITING L FOR NEGATIVE IS "CR" - fixed insertion at a TRAILING character-1, literal wider
      *>    than one: size 3 + 2 = 5; SR12c gives the positive side two spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB491VW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-ITEM PIC IS L999.99 EDITING L FOR NEGATIVE IS "DEBIT ".
       01 B-ITEM PIC IS LLLL9.99F
          EDITING L FOR NEGATIVE IS "("
          EDITING F FOR NEGATIVE IS ")".
       01 C-ITEM PIC IS LLLL9.99 EDITING L FOR NEGATIVE IS "DEBIT ".
       01 D-ITEM PIC XXTXX EDITING T IS "::".
       01 E-ITEM PIC NNTNN EDITING T IS N"::".
       01 F-ITEM PIC 999L EDITING L FOR NEGATIVE IS "CR".
       PROCEDURE DIVISION.
           MOVE -123.45 TO A-ITEM.
           DISPLAY "A-NEG=[" A-ITEM "] SIZE=" FUNCTION LENGTH(A-ITEM).
           MOVE 123.45 TO A-ITEM.
           DISPLAY "A-POS=[" A-ITEM "]".
           MOVE -123.45 TO B-ITEM.
           DISPLAY "B-NEG=[" B-ITEM "] SIZE=" FUNCTION LENGTH(B-ITEM).
           MOVE -123.45 TO C-ITEM.
           DISPLAY "C-NEG=[" C-ITEM "] SIZE=" FUNCTION LENGTH(C-ITEM).
           MOVE "ABCD" TO D-ITEM.
           DISPLAY "D=[" D-ITEM "] SIZE=" FUNCTION LENGTH(D-ITEM).
           DISPLAY "E-SIZE=" FUNCTION LENGTH(E-ITEM).
           MOVE -12 TO F-ITEM.
           DISPLAY "F-NEG=[" F-ITEM "] SIZE=" FUNCTION LENGTH(F-ITEM).
           MOVE 12 TO F-ITEM.
           DISPLAY "F-POS=[" F-ITEM "]".
           GOBACK.
END PROGRAM PB491VW.
*>--- test
*> id: pb528_picture_editing_transparency_2023
*> rules: [SR-13.18.40.3-12, SR-13.18.40.3-14, SR-13.18.40.3-24]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB528 / PB855 - the COBOL-2023 leg: an IS-form PICTURE EDITING character-1 is DELIBERATELY
      *> TRANSPARENT to the 13.18.40.6 Table 10 precedence walk, and this golden is what holds that determination
      *> in place. 13.18.40.6 gives a Table-10 precedence to 'es' ALONE - "If the EDITING phrase is specified,
      *> the precedence of 'es' as related to Table 10 ... has the same precedence as the 'cs' symbol in the
      *> column and row of non-floating insertion symbols" - and 13.18.40.3 SR12 makes 'es' the EXTENDED
      *> (FOR-phrase) symbol only: "If literal-1 is specified, character-1 is a fixed editing sign control
      *> symbol. If the FOR phrase is specified, character-1 is an extended editing sign control symbol."
      *> So the FOR form takes the 'cs' role (kb/Work PB855: negative/pb855-picture-editing-es-placement and
      *> 2023/pb855_picture_editing_es_placement), except against another currency-like symbol, where SR25
      *> ("the first occurrence of the EDITING phrase ... for the leftmost symbol in character-string-1 and the
      *> second occurrence ... for the rightmost symbol") and SR26 own the order; the IS form has no Table-10
      *> precedence at all (rule 3 makes it simple insertion), so it constrains no neighbour - N01 and N02.
      *>
      *> N01 9L9 EDITING L IS ":" with 12 - 13.18.40.5 rule 3 (simple insertion): character-1 inserts
      *>     literal-1 at each occurrence, sign-independent => "1:2".
      *> N02 9LL EDITING L IS ":" with 5 - two adjacent character-1 after the digit: SR12 a's second bullet
      *>     ("at least two occurrences of one of the symbols from the set character-1 ...") is met, and
      *>     what it proves is the ACCEPT the Table-10 'cs' mapping would have refused (row 'cs' trailing
      *>     has a BLANK 'cs' leading column). Rule 3 makes each character-1 a simple insertion symbol, so
      *>     the item is the digit then ":" at each occurrence => "5::". (kb/Work PB529: this item was `LL`
      *>     with no 9 until the SR14 lower bound became a screen of its own - two simple insertion symbols
      *>     describe ZERO digit positions, and 13.18.40.3 SR14 requires 1 through 31 for a numeric-edited
      *>     item; negative/pb529-picture-no-digit-position pins `PIC LL EDITING L IS ":"` as COBOL2882.)
      *> N03 L99F EDITING L FOR NEGATIVE IS "-" EDITING F FOR POSITIVE IS "+" with -12 - SR24's "either
      *>     one or two extended editing sign control symbols may be used" and SR25's leftmost/rightmost
      *>     placement. Table 9: character-1 with the NEGATIVE phrase renders literal-2 over a negative
      *>     value, and the POSITIVE phrase renders spaces over one => "-12 ".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB528EDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N01 PIC 9L9 EDITING L IS ":".
       01 N02 PIC 9LL EDITING L IS ":".
       01 N03 PIC L99F EDITING L FOR NEGATIVE IS "-"
                       EDITING F FOR POSITIVE IS "+".
       PROCEDURE DIVISION.
           MOVE 12 TO N01
           MOVE 5 TO N02
           MOVE -12 TO N03
           DISPLAY "N01=[" N01 "]"
           DISPLAY "N02=[" N02 "]"
           DISPLAY "N03=[" N03 "]"
           GOBACK.
END PROGRAM PB528EDT.
*>--- test
*> id: pb528-picture-composition-decimal-comma
*> rules: [SR-13.18.40.3-13, SR-13.18.40.3-17, SR-13.18.40.3-20]
*> portable: unverified
*>---
      *> kb/Work PB528 - ISO 1989:2023 13.18.40.3 SR13: "When the DECIMAL-POINT IS COMMA clause is specified,
      *> the symbol comma is the decimal separator and the symbol period is the grouping separator. The rules
      *> for the symbol period apply to the symbol comma, and the rules for the symbol comma apply to the
      *> symbol period." 13.18.40.6 says the same of the precedence rules: "When the DECIMAL-POINT IS COMMA
      *> clause is specified, the precedence rules for the symbols comma and period are interchanged."
      *> SR13's second sentence was VACUOUS while the period rules it transfers did not exist. It is not any
      *> more: each entry is the comma-mode image of a rule the sibling golden proves in period mode, and
      *> each is COBOL1934 naming both the transferred rule and SR13.
      *>
      *> PE01  SR20 through SR13 - 'V' and the DECIMAL separator, which is now the comma.
      *> PE02  SR17 through SR13 - 'P' and the decimal separator.
      *> PE03  SR12 b through SR13 - the decimal separator may appear only once; the two PERIODS beside it are
      *>     now GROUPING separators and may repeat, which is exactly what the positive golden proves.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB528DPC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PE01 PIC 9V9,9.
       01 PE02 PIC PP99,99.
       01 PE03 PIC 9.999,999,99.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb529-picture-editing-no-digit-position
*> rules: [SR-13.18.40.3-14]
*> portable: unverified
*>---
      *> kb/Work PB529 - SR14's LOWER BOUND, reached through the one shape SR12 a's composition test lets past.
      *> ISO 1989:2023 13.18.40.3 SR14: "For data items of category numeric, and for fixed-point data items of
      *> category numeric-edited, the number of digit positions described by character-string-1 shall range from 1
      *> through 31." SR12 a is satisfied by "at least two occurrences of one of the symbols from the set
      *> character-1 ...", so `PIC LL EDITING L IS ":"` passes the composition validator - but 13.18.40.5 rule 3
      *> makes a character-1 given literal-1 a SIMPLE INSERTION symbol, and a simple insertion symbol is no digit
      *> position (13.18.40.4 GR14 counts only 9, Z, * and the floating symbols, and 'P'), so the picture
      *> describes ZERO digit positions and SR14 refuses it. The digit-capacity screen used to be skipped on
      *> exactly that count (its guard was DigitPositions > 0) and the item was accepted, a numeric-edited item
      *> that holds no digit; it now asks the lower bound itself, COBOL2882.
      *> Pinned at 2023: the EDITING phrase is a COBOL-2023 introduction.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB529NCE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NC1 PIC LL EDITING L IS ":".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb529-picture-no-digit-position
*> rules: [SR-13.18.40.3-14]
*> portable: unverified
*>---
      *> kb/Work PB529 - SR14's LOWER BOUND. ISO 1989:2023 13.18.40.3 SR14: "For data items of category
      *> numeric, and for fixed-point data items of category numeric-edited, the number of digit positions
      *> described by character-string-1 shall range from 1 through 31." A string with NO digit position is
      *> therefore illegal source at every edition. 13.18.40.4 GR14 row P counts the symbols that ARE digit
      *> positions - "The symbol 'P' is not counted in the size of the item, but each symbol 'P' is counted in
      *> the maximum number of digit positions" - and 'V', 'S', a single '$' or a single '+' are none of them.
      *> The digit-capacity screen once skipped exactly this count (its guard was DigitPositions > 0), so only
      *> the composition validator stood between these pictures and a ZERO-LENGTH category-numeric item whose
      *> every store is discarded; the screen now asks the lower bound itself (EditionContext.CheckDigitCapacity,
      *> COBOL2882) and the composition validator reports the same pictures first as COBOL1934.
      *>
      *> The rule is the same at every edition (SR14 and SR12 a are 1985 rules too), so all four reject.
      *>
      *> NC1  V   - an assumed decimal point and nothing to align.
      *> NC2  $   - ONE currency symbol: a floating string needs two, so it adds no digit position.
      *> NC3  +   - ONE sign symbol: the same.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB529NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NC1 PIC V.
       01 NC2 PIC $.
       01 NC3 PIC +.
       PROCEDURE DIVISION.
           STOP RUN.
