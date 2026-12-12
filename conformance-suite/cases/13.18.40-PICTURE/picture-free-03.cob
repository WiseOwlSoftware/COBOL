*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb5988-picture-no-digit-position-cites-1985
*> rules: [SR-13.18.40.3-14]
*> portable: unverified
*>---
      *> kb/Work PB5988 - THE 1985 CITATION OF THE "NO DIGIT POSITION" REFUSAL. ANSI X3.23-1985 5.9.6 (Precedence
      *> Rules) says: "At least one of the symbols 'A', 'X', 'Z', '9', or '*' or at least two occurrences of one of
      *> the symbols '+', '-', or 'cs' must be present in a PICTURE character-string." A lone '$' is one
      *> occurrence of 'cs' and no other listed symbol, so the string is illegal at --std 85, and the refusal
      *> names 5.9.6, the paragraph that states the rule, not 5.9.4 GR3a (which defines a numeric item's symbols
      *> and its 1 to 18 digit positions). The refusal itself is pb529-picture-no-digit-position's; this test
      *> pins the 1985 text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5988NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NC1 PIC $.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
*>--- test
*> id: pb535-picture-no-category
*> rules: [SR-13.18.40.3-14, GR-13.18.40.4-3, GR-13.18.40.4-11]
*> portable: unverified
*>---
      *> kb/Work PB535 - A CHARACTER-STRING THAT DEFINES NO CATEGORY. ISO 1989:2023 13.18.40.4 GR3 lets a
      *> PICTURE clause define the subject of the entry to fall into ONE OF EIGHT categories, and each of
      *> GR5-GR13 states the character-string that defines its own. A string built only from 'S', 'V' and 'P'
      *> satisfies none of them: GR11, the only rule whose alphabet those three symbols belong to, requires
      *> that character-string-1 "shall include at least one symbol '9'" and admits 'P', 'S' and 'V' only
      *> BESIDE that '9'. 13.18.40.3 SR12 a says the same from the other side - character-string-1 shall
      *> contain at least one of 'A', 'N', 'X', 'Z', '1', '9', '*' or at least two occurrences of one of
      *> character-1, 'x', '+', '-' and the currency symbol - so the diagnostic is COBOL1934.
      *>
      *> Each of these bound a ZERO-LENGTH category-numeric item, silently, at every edition, for as long as
      *> nothing read symbol COMBINATION: the pure-numeric arm of the analyzer is the FALL-THROUGH, reached
      *> by exhaustion. A zero-length elementary item inside a group mis-lays every following member.
      *> GR11 and SR12 a are rules of every edition from 1985 on, so all four reject.
      *>
      *> NC1  S     - a lone operational sign: no digit position, no character position.
      *> NC2  PPP   - three scaling positions, none of which GR14 counts in the size of the item.
      *> NC3  SV    - a sign and an assumed decimal point, with no digit between them to align.
      *> NC4  SPPP  - the same with the scaling positions; still not one symbol '9'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB535NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NC1 PIC S.
       01 NC2 PIC PPP.
       01 NC3 PIC SV.
       01 NC4 PIC SPPP.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb66-float-edited-picture-symbols
*> rules: [SR-13.18.40.3-15, SR-13.18.40.3-23, GR-13.18.40.4-13]
*> portable: unverified
*>---
      *> ISO 1989:2023 13.18.40.4 GR13 b): the significand of a floating-point numeric-edited picture is a numeric
      *> or fixed-point numeric-edited character-string with NEITHER floating insertion NOR zero suppression, and
      *> 13.18.40.6 Table 10 (row E) admits only B 0 / , . a leading + or - and 9 before the E: V, P, S, Z, *, CR,
      *> DB and the currency symbol are illegal in the significand; the exponent is exactly +9{1..4} (a sign is
      *> required, at most four digits, no other symbol); one E only; the EDITING phrase applies to a fixed-point
      *> result (SR8); a SIGN clause needs an S (13.18.52.3 SR1); the significand holds 1..36 digits (§2023:13.18.40.3 SR15) and
      *> at least one. Every entry below is COBOL1658 (kb/Work PB66) except BE, whose SIGN clause is the
      *> general 13.18.52.3 SR1 subject screen, COBOL2422 (kb/Work PB537).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB66NSYM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 9V99E+99.
       01 B2 PIC ZZ9.99E+99.
       01 B3 PIC **9.99E+99.
       01 B4 PIC 9PPE+99.
       01 B5 PIC S9.99E+99.
       01 B6 PIC 9.99CRE+99.
       01 B7 PIC 9.99DBE+99.
       01 B8 PIC $9.99E+99.
       01 B9 PIC 9.99E99.
       01 BA PIC 9.99E+9(5).
       01 BB PIC 9.99E-99.
       01 BC PIC 9.99E+99E+99.
       01 BD PIC +++9.99E+99.
       01 BE PIC 9.99E+99 SIGN IS LEADING SEPARATE.
       01 BF PIC ---.--E+99.
       01 BG PIC 9(37)E+99.
       01 BH PIC E+99.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb3221-picture-p-between-extended-float
*> rules: [SR-13.18.40.3-16]
*> portable: unverified
*>---
      *> kb/Work PB3221 - ISO 1989:2023 13.18.40.3 SR16: "The symbol 'P' may appear only as a continuous
      *> string of 'P's in the leftmost or rightmost digit positions in character-string-1." 13.18.40.5 rule 6
      *> names the extended editing sign control symbols among the floating insertion symbols, so the
      *> floating string LL holds a digit position, and the 'P's of LLPP99 stand BETWEEN it and the '9's:
      *> neither leftmost nor rightmost. The composition validator left the extended symbols out of its
      *> digit positions, so this bound and the analyzer (which counted them) gave it scale 0: MOVE -5
      *> rendered "  00". The entry is COBOL1934 naming SR16. The EDITING phrase is a COBOL-2023
      *> introduction, so 2023 is the only edition at which the rule can bite here; the below-2023 gate is
      *> negative/pb490-picture-editing-at-85. The positive sibling is
      *> 2023/pb3221_picture_p_beside_extended_float_2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3221PB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PB01 PIC LLPP99 EDITING L FOR NEGATIVE IS "-".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb3221_picture_p_beside_extended_float_2023
*> rules: [SR-13.18.40.3-16, SR-13.18.40.3-19, GR-13.18.40.4-14]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB3221 - a 'P' string to the RIGHT of an extended editing sign control symbol's floating
      *> string. ISO 1989:2023 13.18.40.5 rule 6 names "the extended editing sign control symbols, if
      *> specified" among the floating insertion symbols, and its second floating symbol "represents the
      *> leftmost limit of the numeric data", so the string's positions are digit positions exactly as a
      *> floating currency string's are. The 'P's of LLLPP therefore stand in the RIGHTMOST digit positions
      *> (13.18.40.3 SR16), and 13.18.40.4 GR14 puts the assumed decimal point "to the right of the string of
      *> 'P's": the value is held in hundreds. SR19 lets a 'V' "immediately follow the last symbol 'P'".
      *> The composition validator counted only '+', '-' and the currency symbol as floating digit positions
      *> while the analyzer counted every floating symbol, so it read the 'P's of LLLPPV as a LEADING string
      *> and refused the 'V' after them (COBOL1935, legal source rejected); both now read the one list.
      *> The negative sibling negative/pb3221-picture-p-between-extended-float holds the shape SR16 refuses.
      *>
      *> P01 LLLPPV with -300: 300 is 3 hundreds; the floating string's two digit positions hold 03, the
      *>     leading zero is replaced and the NEGATIVE literal floats to its left => " -3".
      *> P02 the same item with 1200: 12 hundreds; POSITIVE is not written, so the sign position takes the
      *>     default, one space (13.18.40.3 SR12 c) => " 12".
      *> P03 LLLPP with -300 - the same picture without the 'V', which the old reading already accepted
      *>     and scaled the same way => " -3".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3221PF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P01 PIC LLLPPV EDITING L FOR NEGATIVE IS "-".
       01 P03 PIC LLLPP EDITING L FOR NEGATIVE IS "-".
       PROCEDURE DIVISION.
           MOVE -300 TO P01
           DISPLAY "P01=[" P01 "]"
           MOVE 1200 TO P01
           DISPLAY "P02=[" P01 "]"
           MOVE -300 TO P03
           DISPLAY "P03=[" P03 "]"
           GOBACK.
END PROGRAM PB3221PF.
*>--- test
*> id: pb528-picture-precedence
*> rules: [SR-13.18.40.3-2, SR-13.18.40.3-25, SR-13.18.40.3-26, SR-13.18.40.3-27]
*> portable: unverified
*>---
      *> kb/Work PB528 - the SECOND obligation of ISO 1989:2023 13.18.40.3 SR2: "Character-string-1 shall
      *> consist of an allowable COMBINATION of characters used as picture symbols. The allowable combinations
      *> of symbols for a PICTURE clause are specified in 13.18.40.6, Precedence rules." Nothing read a
      *> symbol's POSITION, so none of these was ever tested. Each is COBOL1935. Table 10's blank cell is
      *> a PROHIBITION, and an 'x' means the column symbol "may precede (but not necessarily immediately)"
      *> the row symbol, so the relation binds NON-ADJACENT pairs too.
      *>
      *> PD01  row 'Z *' left-of-point, column '9' is BLANK: no '9' may precede a zero-suppression symbol.
      *> PD02  row 'V', column 'A X' is BLANK: no 'A' or 'X' may precede the implied decimal point.
      *> PD03  row '9', column 'CR DB' is BLANK - in fact the WHOLE 'CR DB' column is blank, which is how the
      *>     standard says CR/DB is the last symbol. MOVE -1 through this rendered 00CR01.
      *> PD04  the whole 'Z *' right-of-point row is reached only past the point; here 'Z' follows '9' across
      *>     the decimal separator and row 'Z *' right-of-point column '9' is BLANK.
      *> PD05  SR25 needs no rule of its own: a lone '+' is a NON-FLOATING sign, its two roles are "the first
      *>     symbol" and "the last symbol", and 9+9 can be neither - row '+ -' leading is entirely blank
      *>     (nothing may precede a leading sign) and the '+ -' trailing COLUMN is entirely blank (nothing
      *>     may follow a trailing one).
      *> PD06  SR26 likewise: a lone currency symbol is the leftmost symbol "optionally preceded by one of the
      *>     symbols '+' or '-'", or the rightmost "optionally followed by one of '+', '-', 'CR' or 'DB'".
      *>     Row 'cs' leading admits ONLY the '+ -' leading column, so 9$9 has no assignable role.
      *> PD07  SR27 likewise: PIC ++$$$ asks for two floating strings, and row 'cs' floating-left has a BLANK
      *>     '+ -' floating-left column.
      *> PD08  a 'V' between digits and a trailing 'P' string: 13.18.40.4 GR14 puts the assumed point to the
      *>     RIGHT of a rightmost 'P' string, which contradicts the V, and Table 10 refuses the pair - row
      *>     'P' (either row) has a BLANK 'V' column for the left-of-point row and a blank '9' column for the
      *>     right-of-point one. SR19's letter alone does not make this string allowable.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB528PRE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PD01 PIC 9ZZ.
       01 PD02 PIC XV9.
       01 PD03 PIC 99CR99.
       01 PD04 PIC 99.9Z.
       01 PD05 PIC 9+9.
       01 PD06 PIC 9$9.
       01 PD07 PIC ++$$$.
       01 PD08 PIC 99VPP.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb66_float_edited_picture
*> rules: [SR-13.18.40.3-23, GR-13.18.40.4-13, GR-13.18.40.5-8, SR-13.18.63.3-6, GR-14.6.8.4-1, GR-14.6.8.4-2, GR-14.7.5-3, GR-14.7.5-4, SR-14.9.2.3-4, GR-14.9.2.4-2, GR-14.9.25.4-5, GR-14.9.25.4-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB66 - the FLOATING-POINT NUMERIC-EDITED picture (13.18.40.4 GR13 b: a significand character-string and
      *> an exponent +9{1..4} joined by the symbol E; category numeric-edited, class alphanumeric). A store
      *> normalizes the value so the significand's leading digit is nonzero (14.6.8.4 GR1), aligns and truncates
      *> per 13.18.40 (GR2); a zero value zeroes every digit position with positive signs (13.18.40.5 r8);
      *> a value farther from zero than the picture permits is EC-DATA-OVERFLOW (unchecked here: the pinned
      *> saturated image, CONFORMANCE.md), one nearer to zero is treated as zero (14.9.25.4 GR6 item 4); the
      *> item de-edits as a numeric-edited sender (14.9.25.4 GR5 - the algebraic value); an arithmetic
      *> statement's floating-point edited resultant takes the size error condition in BOTH directions out of
      *> range (14.7.5 cases 3 and 4 - the receiver unchanged), else the MOVE disposition. Every expected image
      *> is derived from the rules, not observed: -12345.678 into -9.9(5)E+99 is significand 123456 (the six
      *> digits after truncation) at exponent 4 -> -1.23456E+04.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB66FE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC -9.9(5)E+99.
       01 E2 PIC +9(3).9(2)E+999.
       01 E3 PIC 9.99E+9.
       01 E4 PIC -9(2).9(3)E+99.
       01 E5 PIC +9.9(3)E+99 VALUE 1.5E+3.
       01 E6 PIC +9.9(3)E+99 VALUE ZERO.
       01 E7 PIC -9.9(3)E+99 VALUE 0.
       01 E8 PIC 9.9(3)E+99 BLANK WHEN ZERO.
       01 E9 PIC 9(3)E+99.
       01 N1 PIC S9(5)V9(3) VALUE -12345.678.
       01 N2 PIC S9(5)V9(3).
       01 F1 USAGE FLOAT-LONG VALUE 6.02214076E+23.
       01 X1 PIC X(12).
       01 NE PIC -ZZ,ZZ9.99.
       PROCEDURE DIVISION.
           DISPLAY "VALUE E5=[" E5 "] E6=[" E6 "] E7=[" E7 "]".
           MOVE N1 TO E1
           DISPLAY "N1->E1 [" E1 "]".
           MOVE N1 TO E2
           DISPLAY "N1->E2 [" E2 "]".
           MOVE 0 TO E1
           DISPLAY "0->E1  [" E1 "]".
           MOVE ZERO TO E2
           DISPLAY "0->E2  [" E2 "]".
           MOVE 0 TO E8
           DISPLAY "0->E8  [" E8 "] (BLANK WHEN ZERO)".
           MOVE 0.00012345 TO E3
           DISPLAY "->E3   [" E3 "]".
           MOVE 999 TO E3
           DISPLAY "999->E3[" E3 "]".
           MOVE 1.0E+10 TO E3
           DISPLAY "1E+10  [" E3 "] (overflow, unchecked: the pinned image)".
           MOVE 1.0E-12 TO E3
           DISPLAY "1E-12  [" E3 "] (underflow: zero)".
           MOVE F1 TO E1
           DISPLAY "F1->E1 [" E1 "]".
           MOVE -5 TO E4
           DISPLAY "-5->E4 [" E4 "]".
           MOVE 1234 TO E9
           DISPLAY "1234->E9 [" E9 "]".
           MOVE N1 TO E1
           MOVE E1 TO N2
           DISPLAY "E1->N2 [" N2 "]".
           MOVE E1 TO X1
           DISPLAY "E1->X1 [" X1 "]".
           MOVE E1 TO E2
           DISPLAY "E1->E2 [" E2 "]".
           MOVE E1 TO NE
           DISPLAY "E1->NE [" NE "]".
           MOVE E4 TO N2
           DISPLAY "E4->N2 [" N2 "]".
           COMPUTE E3 = 999 * 100
           DISPLAY "COMPUTE [" E3 "]".
           COMPUTE E3 = 1.0E+12
               ON SIZE ERROR DISPLAY "SIZE ERROR (overflow)"
           END-COMPUTE
           DISPLAY "after   [" E3 "] unchanged".
           COMPUTE E3 = 1.0E-12
               ON SIZE ERROR DISPLAY "SIZE ERROR (underflow)"
           END-COMPUTE
           DISPLAY "after   [" E3 "] unchanged".
           COMPUTE E3 = 1.0E+12
           DISPLAY "no phrase [" E3 "] (the MOVE disposition: pinned)".
           MULTIPLY 2 BY N1 GIVING E2
           DISPLAY "MULTIPLY [" E2 "]".
           DIVIDE 3 INTO 1 GIVING E1
           DISPLAY "DIVIDE   [" E1 "]".
           ADD 1 0.5 GIVING E4
           DISPLAY "ADD      [" E4 "]".
           GOBACK.
END PROGRAM PB66FE.
*>--- test
*> id: pb530-picture-editing-extended-count
*> rules: [SR-13.18.40.3-24]
*> portable: unverified
*>---
      *> kb/Work PB530 - ISO 1989:2023 13.18.40.3 SR24, SECOND sentence: "For extended editing sign control
      *> symbols, either one or two extended editing sign control symbols may be used in character-string-1."
      *> A THIRD FOR phrase exceeds that maximum, and nothing counted them: PIC 9L9F9G with three phrases
      *> bound clean and rendered MOVE -12 as "0(1)2]". The bound is what makes SR25's second sentence
      *> well-formed at all - that rule pairs the FIRST phrase with the leftmost symbol and the SECOND with
      *> the rightmost and says nothing about a third. COBOL1985; 2023 only (the EDITING phrase is a
      *> COBOL-2023 introduction, Annex E.3.3 item 19).
      *>
      *> An extended symbol is the FOR form ALONE (SR12: "If literal-1 is specified, character-1 is a fixed
      *> editing sign control symbol. If the FOR phrase is specified, character-1 is an extended editing sign
      *> control symbol"), so any number of IS-form simple-insertion phrases is untouched by this rule - the
      *> positive golden 2023/pb528_picture_editing_transparency_2023 keeps that leg honest.
      *>
      *> PX01 9L9F9G with three FOR phrases, in the conforming left-to-right order, so SR25 is satisfied and
      *>     SR24 is the only rule the string breaks.
      *> PX02 L9L9L with ONE FOR phrase (kb/Work PB855): the bound is over SYMBOLS - each fixed occurrence and
      *>     each floating string of one character-1 - not over phrases, so three fixed occurrences of one
      *>     letter are three extended symbols.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB530PXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PX01 PIC 9L9F9G EDITING L FOR NEGATIVE IS "("
                          EDITING F FOR NEGATIVE IS ")"
                          EDITING G FOR NEGATIVE IS "]".
       01 PX02 PIC L9L9L EDITING L FOR NEGATIVE IS "(".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb530-picture-editing-phrase-order
*> rules: [SR-13.18.40.3-25]
*> portable: unverified
*>---
      *> kb/Work PB530 - ISO 1989:2023 13.18.40.3 SR25, SECOND sentence: "When extended editing sign control
      *> symbols are used and two are specified, the first occurrence of the EDITING phrase shall be for the
      *> leftmost symbol in character-string-1 and the second occurrence shall be for the rightmost symbol in
      *> character-string-1." The compiler paired each phrase to its character-1 BY NAME and never consulted
      *> the order, so both entries below used to bind - and the order is not cosmetic: each extended symbol
      *> renders its own literal at its own position, so PO01 rendered MOVE -1.5 as ")001.50(" where the
      *> conforming spelling (positive golden 2023/pb530_picture_editing_order_2023) renders "(001.50)".
      *> Each entry is COBOL1984. The EDITING phrase is a COBOL-2023 introduction (Annex E.3.3 item 19),
      *> so 2023 is the only edition at which the rule can bite; the below-2023 gate is the separate golden
      *> negative/pb490-picture-editing-at-85.
      *>
      *> THE READING (kb/Work PB855, replacing PB530's): the sentence is read AS WRITTEN - the first phrase's
      *> character-1 IS character-string-1's leftmost symbol and the second's IS its rightmost - because
      *> 13.18.40.6's "has the same precedence as the 'cs' symbol" sentence is applied to every symbol but another
      *> currency-like one (PictureComposition.Precedence), so Annex D.24's PIC IS L9999.99F is no longer at odds
      *> with Table 10's blank leading-currency-before-trailing-currency cell. PB530 had read "the leftmost
      *> symbol" as the leftmost of the TWO, charging only the phrase order.
      *>
      *> PO01 F999.99L with the 'L' phrase written first - 'F' is the leftmost symbol and its phrase is
      *>     written second.
      *> PO02 L99F with the 'F' phrase written first - the same rule on the other pair of ends.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB530POR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PO01 PIC F999.99L EDITING L FOR NEGATIVE IS "("
                            EDITING F FOR NEGATIVE IS ")".
       01 PO02 PIC L99F EDITING F FOR NEGATIVE IS "("
                        EDITING L FOR NEGATIVE IS ")".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb855-picture-editing-es-mid-string
*> rules: [SR-13.18.40.3-25]
*> portable: unverified
*>---
      *> kb/Work PB855 - ISO 1989:2023 13.18.40.6 (Precedence rules), the closing sentence: "If the EDITING phrase is
      *> specified, the precedence of 'es' as related to Table 10, Format 1 picture symbol order of precedence, has
      *> the same precedence as the 'cs' symbol in the column and row of non-floating insertion symbols." 'es' is the
      *> EXTENDED editing sign control symbol (13.18.40.3 SR12: character-1 written with the FOR phrase), and a
      *> non-floating currency symbol is the first or second symbol of the string (the leftmost column and row of
      *> Table 10) or its last or penultimate symbol (the rightmost) - never between two digit positions. A
      *> character-1 of the FOR form in the middle of the digits therefore has no precedence the table admits:
      *> PE01 99L99 - read as a leading 'cs', the 'L' may follow nothing but a leading sign; read as a trailing 'cs',
      *>     nothing but a trailing sign or CR/DB may follow it, and a '9' does. Before kb/Work PB855 the string
      *>     bound clean and MOVE -12.3 rendered "00(12", a spelling no general rule of the standard describes.
      *> The IS form (simple insertion, rule 3) has no Table-10 precedence and stays legal anywhere:
      *> positive golden 2023/pb528_picture_editing_transparency_2023 N01 (9L9 EDITING L IS ":"). COBOL1935, 2023
      *> only (the EDITING phrase is a COBOL-2023 introduction, Annex E.3.3 item 19).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB855MID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PE01 PIC 99L99 EDITING L FOR NEGATIVE IS "(".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb530_picture_editing_order_2023
*> rules: [SR-13.18.40.3-25, SR-13.18.40.3-26]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB530 / PB855 - the COBOL-2023 leg: ISO 1989:2023 13.18.40.3 SR25's second sentence is a
      *> PLACEMENT rule, and these are the spellings that obey it. "When extended editing sign control symbols
      *> are used and two are specified, the first occurrence of the EDITING phrase shall be for the leftmost
      *> symbol in character-string-1 and the second occurrence shall be for the rightmost symbol in
      *> character-string-1." The negative siblings negative/pb530-picture-editing-phrase-order (the reversed
      *> spellings, COBOL1984) and negative/pb855-picture-editing-es-placement (a symbol where no
      *> currency symbol could stand, COBOL1935; two symbols that are not the string's two ends,
      *> COBOL1984) hold what it refuses; this golden holds the images the legal spellings render.
      *>
      *> E01 F999.99L, the 'F' phrase first, with -1.5. Both extended symbols render their NEGATIVE literal
      *>     (Table 9: "character-1 NEGATIVE phrase ... literal-2" over a negative value), each at its own
      *>     position, over 3 + 2 digit positions => "(001.50)". The reversed phrase order renders
      *>     ")001.50(" - the same characters at the opposite ends, which is why the rule exists.
      *> E02 L9999.99F with -123.45 - Annex D.24's OWN example, "it is quite common to represent negative
      *>     items by enclosing them in parentheses". Four integer digit positions hold 0123 => "(0123.45)".
      *> E03 L99F with -12 - the pair at the two ends of a string with no point => "(12)".
      *> E04 9999L with -12.3 - a SINGLE extended symbol takes the precedence of a fixed currency symbol
      *>     (13.18.40.6: "has the same precedence as the 'cs' symbol in the column and row of non-floating
      *>     insertion symbols"), here the trailing one: last. Four digit positions, no decimal point
      *>     position, so -12.3 is held as 0012 => "0012(". (The mid-string spelling 99L99 is refused:
      *>     negative/pb855-picture-editing-es-placement.)
      *> E05 L$999 with -12 - SR26's SECOND sentence, the LEGAL leg: "the currency symbol when used shall
      *>     be either the leftmost symbol in character-string-1, optionally preceded by character-1". The
      *>     'L' renders its NEGATIVE literal, the fixed '$' its own position => "($012".
      *> E06 999$L with -12 - the other leg, "the rightmost symbol ... optionally followed by character-1"
      *>     => "012$(". The ILLEGAL placement (99$9L) is negative/pb530-picture-editing-currency-placement.
      *> E07 L999L with -12 - TWO FIXED occurrences of ONE character-1 under one phrase. Rule 6's floating
      *>     insertion is "a string of at least two identical" symbols, an adjacency property and not a
      *>     count of occurrences, so these are two fixed insertion symbols (rule 5), each rendering the
      *>     NEGATIVE literal at its own position => "(012(". (The occurrence count made the compiler read
      *>     them as one floating string and print "(0012".)
      *> E08 L$999F with -12 - the currency symbol second, between the two extended symbols, which are the
      *>     string's leftmost and rightmost symbols (SR25) => "($012)".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB530EOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E01 PIC F999.99L EDITING F FOR NEGATIVE IS "("
                           EDITING L FOR NEGATIVE IS ")".
       01 E02 PIC L9999.99F EDITING L FOR NEGATIVE IS "("
                            EDITING F FOR NEGATIVE IS ")".
       01 E03 PIC L99F EDITING L FOR NEGATIVE IS "("
                       EDITING F FOR NEGATIVE IS ")".
       01 E04 PIC 9999L EDITING L FOR NEGATIVE IS "(".
       01 E05 PIC L$999 EDITING L FOR NEGATIVE IS "(".
       01 E06 PIC 999$L EDITING L FOR NEGATIVE IS "(".
       01 E07 PIC L999L EDITING L FOR NEGATIVE IS "(".
       01 E08 PIC L$999F EDITING L FOR NEGATIVE IS "("
                         EDITING F FOR NEGATIVE IS ")".
       PROCEDURE DIVISION.
           MOVE -1.5 TO E01
           MOVE -123.45 TO E02
           MOVE -12 TO E03
           MOVE -12.3 TO E04
           MOVE -12 TO E05
           MOVE -12 TO E06
           MOVE -12 TO E07
           MOVE -12 TO E08
           DISPLAY "E01=[" E01 "]"
           DISPLAY "E02=[" E02 "]"
           DISPLAY "E03=[" E03 "]"
           DISPLAY "E04=[" E04 "]"
           DISPLAY "E05=[" E05 "]"
           DISPLAY "E06=[" E06 "]"
           DISPLAY "E07=[" E07 "]"
           DISPLAY "E08=[" E08 "]"
           GOBACK.
END PROGRAM PB530EOR.
*>--- test
*> id: pb855-picture-editing-es-two-before-cs
*> rules: [SR-13.18.40.3-25, SR-13.18.40.3-26]
*> portable: unverified
*>---
      *> kb/Work PB855 - ISO 1989:2023 13.18.40.3 SR24 and SR25 (second sentences) and SR26 (second sentence).
      *> SR26: "For extended editing sign control, the currency symbol when used shall be either the leftmost symbol
      *> in character-string-1, optionally preceded by character-1" - ONE character-1, not two. SR25: "When
      *> extended editing sign control symbols are used and two are specified, the first occurrence of the EDITING
      *> phrase shall be for the leftmost symbol in character-string-1 and the second occurrence shall be for the
      *> rightmost symbol in character-string-1." So two extended symbols are the string's two ENDS, and
      *> PE02 LF$999 - 'L' leftmost, 'F' second and the currency symbol third - puts the second symbol's character-1
      *>     nowhere near the rightmost symbol. It bound clean before kb/Work PB855 (the rule was read as constraining
      *>     only the order of the phrases) and rendered MOVE -12 as "()$012". COBOL1984, 2023 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB855TWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PE02 PIC LF$999 EDITING L FOR NEGATIVE IS "("
                          EDITING F FOR NEGATIVE IS ")".
       PROCEDURE DIVISION.
           STOP RUN.
