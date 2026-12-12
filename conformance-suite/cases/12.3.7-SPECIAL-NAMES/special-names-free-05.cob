*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1091-class-supplementary-through
*> rules: [SR-12.3.7.3-17]
*> portable: unverified
*>---
      *> ISO 12.3.7.4 GR12 (cite.py --check 12.3.7.4 "the contiguous characters in
      *> the native character set beginning with the character specified by the
      *> value of literal-5, and ending with the character specified by the value
      *> of literal-6, are included in the set of characters identified by
      *> class-name-1" -> OK 12.3.7.4 12)).
      *>
      *> kb/Work PB1091 (SR17 c) 4., in row SR-12.3.7.3-17 since kb/Work
      *> PB55). The ordinals 65536 and 65537 of
      *> UCS-4 name SUPPLEMENTARY characters (two UTF-16 code units each). They
      *> are LEGAL ordinals (12.3.7.3 SR17 c2: each exists in the IN set), and
      *> SR17 c4 - "Each national literal, when a THROUGH phrase is specified,
      *> shall be one character in length" - is a rule about national LITERALS,
      *> not numeric ones, so it is not the rule to name. What a THROUGH phrase
      *> needs is a POSITION in the NATIVE national set (GR12), which a character
      *> of two code units has none in; the standard is silent on the pair, so the
      *> implementor's choice (docs/CONFORMANCE.md DOC-A.1-188) is to refuse it
      *> under GR12's own message. The .err pins that message, and the positive
      *> golden pb1091_class_national_ordinal_in_ucs4 pins the legal neighbours.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1091SUPTHRU.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET U4 FOR NATIONAL IS UCS-4
           CLASS SUP FOR NATIONAL IS 65536 THRU 65537 IN U4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER PIC X.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
*>--- test
*> id: pb1091_class_national_ordinal_in_ucs4
*> rules: [SR-12.3.7.3-17]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1091 - the legal neighbours of pb1091-class-supplementary-through (the negative).
      *> ISO 12.3.7.4 GR12 a): "When the literal is numeric, the ordinal number of a character within the relevant
      *> native character set, or, when the IN phrase is specified, within the character set referenced by
      *> alphabet-name-4." GR7 f: the UCS-4 set is ISO/IEC 10646's, so ordinal n names the scalar value n - 1 for
      *> every BMP character below the surrogate block: ordinal 66 is U+0041 'A' and ordinal 91 is U+005A 'Z'.
      *> 12.3.7.3 SR17 c2 is the only rule of a NUMERIC operand - each ordinal exists in the IN set - and SR17 c4
      *> ("Each national literal, when a THROUGH phrase is specified, shall be one character in length") speaks of
      *> national LITERALS, so `66 THRU 91 IN U4` is legal and is exactly the national letters A through Z.
      *> A supplementary ordinal outside a THROUGH phrase (65537 = U+10800) is legal too: its rule is c2's range.
      *> EXPECTED, DERIVED: N1 = "AB" (U+0041, U+0042) lies in U+0041..U+005A          => N1=YES
      *>                    N2 = "Ab" (U+0041, U+0062) - 'b' is U+0062 = ordinal 99 > 91 => N2=NO
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1091G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET U4 FOR NATIONAL IS UCS-4
           CLASS UPPER-ORD FOR NATIONAL IS 66 THRU 91 IN U4
           CLASS SUP-ORD FOR NATIONAL IS 65537 IN U4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(2) USAGE NATIONAL VALUE N"AB".
       01 N2 PIC N(2) USAGE NATIONAL VALUE N"Ab".
       PROCEDURE DIVISION.
       MAIN.
           IF N1 IS UPPER-ORD
               DISPLAY "N1=YES"
           ELSE
               DISPLAY "N1=NO"
           END-IF
           IF N2 IS UPPER-ORD
               DISPLAY "N2=YES"
           ELSE
               DISPLAY "N2=NO"
           END-IF
           GOBACK.
END PROGRAM PB1091G.
*>--- test
*> id: pb976-class-national-alnum-literal
*> rules: [SR-12.3.7.3-17]
*> portable: unverified
*>---
*> kb/Work PB976 - ISO 12.3.7.3 SR17 c) 3.: "When the NATIONAL phrase is specified: ... Each noninteger
*> literal shall be a national literal."  "0" and "9" are ALPHANUMERIC literals in a FOR NATIONAL
*> class.  The FOR phrase used to be parsed and ignored, so this compiled clean and SR17 was recorded
*> CONFORMS on evidence that never exercised it.  (Below 2002 the FOR phrase itself is the
*> version matrix's refusal.)  Expected: COBOL1671 naming SR17 c3.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB976NEG.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CLASS HN FOR NATIONAL IS "0" THRU "9".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NX PIC N(2) VALUE N"12".
PROCEDURE DIVISION.
    IF NX IS HN DISPLAY "IN" END-IF
    STOP RUN.
*>--- test
*> id: pb110-class-ordinal-range
*> rules: [SR-12.3.7.3-17, GR-12.3.7.4-12]
*> portable: unverified
*>---
      *> ISO 12.3.7.3 SR17 b2: a numeric literal-5 "shall have a value within the range of one through the maximum
      *> number of characters in the native alphanumeric character set" (65 536 here - the UTF-16 repertoire, CA26),
      *> "or, when the IN phrase is specified, the maximum number of characters in the character set referenced by
      *> alphabet-name-4" - COBOL1671 (kb/Work PB110; ordinals above 256 used to degrade to raw text silently).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB110CR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS C2 IS 70000.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb976_class_for_phrase_rules
*> rules: [SR-12.3.7.3-17, GR-12.3.7.4-12]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB976 - the CLASS clause's FOR ALPHANUMERIC / FOR NATIONAL phrase is READ, and every
      *> class-dependent rule of ISO 12.3.7.3 SR17 keys on it; kb/Work PB976's sweep - the CLASS operand
      *> decoder is the ALPHABET clause's (figurative constants and ALL literal-1 are characters, never
      *> their own spelling).  The FOR phrase is a COBOL-2002 introduction, so this is the introducing
      *> edition; the version matrix owns the negative below it, and the SR17 violations are the
      *> negative pb976-class-national-alnum-literal plus ClassClauseForPhraseTests.
      *> DERIVATION of the expected lines (12.3.7.4 GR12 - "The characters specified by the values of
      *> the literals in this clause define the exclusive set of characters of which class-name-1
      *> consists"; 8.8.4.4.4 - the condition is true when the item consists entirely of them):
      *>  . HEX-N FOR NATIONAL: SR17 c3 - each noninteger literal is a NATIONAL literal. N"1F9" is in
      *>    0-9/A-F -> yes; N"1G" has G -> no.
      *>  . ORD-A FOR ALPHANUMERIC ... IN STD1: GR12 a - a numeric literal is the ordinal "within the
      *>    character set referenced by alphabet-name-4"; STANDARD-1 is ISO/IEC 646, whose 66th..68th
      *>    characters (one-based) are A, B, C. "CAB" -> yes; "CAD" -> no.  (SR17 b1 - STD1 defines an
      *>    alphanumeric set, so the IN phrase is legal here.)
      *>  . ORD-N FOR NATIONAL ... IN NAT: the national NATIVE set is UTF-16; ordinals 946..970 are
      *>    U+03B1..U+03C9 (alpha..omega).  N"(alpha)(omega)" -> yes; N"a(omega)" -> no.
      *>  . SPC IS SPACE "X": 8.3.3.6.4 GR1 - SPACE is the space character, so the class is {space, X}:
      *>    "X X" -> yes; "XYX" -> no.  (It used to be the class {S, P, A, C, E, X}.)
      *>  . ALLAB IS ALL "AB": 8.3.3.6.4 GR3 c - "the length of the string is the length of literal-1",
      *>    so the members are A and B: "ABBA" -> yes; "ABC " -> no.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB976CLFOR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD1 FOR ALPHANUMERIC IS STANDARD-1
           ALPHABET NAT FOR NATIONAL IS NATIVE
           CLASS HEX-N FOR NATIONAL IS N"0" THRU N"9" N"A" THRU N"F"
           CLASS ORD-A FOR ALPHANUMERIC IS 66 THRU 68 IN STD1
           CLASS ORD-N FOR NATIONAL IS 946 THRU 970 IN NAT
           CLASS SPC IS SPACE "X"
           CLASS ALLAB IS ALL "AB".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NH PIC N(3) VALUE N"1F9".
       01 NG PIC N(2) VALUE N"1G".
       01 A1 PIC X(3) VALUE "CAB".
       01 A2 PIC X(3) VALUE "CAD".
       01 G1 PIC N(2) VALUE NX"03B103C9".
       01 G2 PIC N(2) VALUE NX"006103C9".
       01 S1 PIC X(3) VALUE "X X".
       01 S2 PIC X(3) VALUE "XYX".
       01 L1 PIC X(4) VALUE "ABBA".
       01 L2 PIC X(4) VALUE "ABC ".
       PROCEDURE DIVISION.
       MAIN.
           IF NH IS HEX-N DISPLAY "NH-HEXN=YES" ELSE DISPLAY "NH-HEXN=NO" END-IF
           IF NG IS HEX-N DISPLAY "NG-HEXN=YES" ELSE DISPLAY "NG-HEXN=NO" END-IF
           IF A1 IS ORD-A DISPLAY "A1-ORDA=YES" ELSE DISPLAY "A1-ORDA=NO" END-IF
           IF A2 IS ORD-A DISPLAY "A2-ORDA=YES" ELSE DISPLAY "A2-ORDA=NO" END-IF
           IF G1 IS ORD-N DISPLAY "G1-ORDN=YES" ELSE DISPLAY "G1-ORDN=NO" END-IF
           IF G2 IS ORD-N DISPLAY "G2-ORDN=YES" ELSE DISPLAY "G2-ORDN=NO" END-IF
           IF S1 IS SPC DISPLAY "S1-SPC=YES" ELSE DISPLAY "S1-SPC=NO" END-IF
           IF S2 IS SPC DISPLAY "S2-SPC=YES" ELSE DISPLAY "S2-SPC=NO" END-IF
           IF L1 IS ALLAB DISPLAY "L1-ALLAB=YES" ELSE DISPLAY "L1-ALLAB=NO" END-IF
           IF L2 IS ALLAB DISPLAY "L2-ALLAB=YES" ELSE DISPLAY "L2-ALLAB=NO" END-IF
           GOBACK.
END PROGRAM PB976CLFOR.
*>--- test
*> id: pb791-currency-boolean-literal-7
*> rules: [SR-12.3.7.3-18]
*> portable: unverified
*>---
      *> kb/Work PB791 - ISO 12.3.7.3 SR18: literal-7 "shall be an alphanumeric or national literal" (cite.py --check
      *> 12.3.7.3 "Literal-7 shall be an alphanumeric or national literal that is not a figurative constant"). A
      *> BOOLEAN literal is of neither class (8.3.3.4), but the screen asked only "is it numeric?", so B"1" reached the
      *> currency-string content rule and was refused there only because its decoded character is a digit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB791F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN B"1" PICTURE SYMBOL "#".
       DATA DIVISION.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb791-currency-figurative-literal-7-picture-symbol
*> rules: [SR-12.3.7.3-18]
*> portable: unverified
*>---
      *> kb/Work PB791 - ISO 12.3.7.3 SR18 in the PICTURE SYMBOL form: "Literal-7 shall be an alphanumeric or national
      *> literal that is not a figurative constant" (cite.py --check 12.3.7.3 "Literal-7 shall be an alphanumeric or
      *> national literal that is not a figurative constant"). This is the form that was a WRONG ANSWER: the bare form
      *> was refused only by accident (SR22's length rule), but with PICTURE SYMBOL the word SPACE decoded to its own
      *> spelling and bound the currency string "SPACE" - PICTURE #9.99 then displayed SPACE1.50. SR18 refuses it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB791B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS SPACE PICTURE SYMBOL "#".
       DATA DIVISION.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb791-currency-null-literal-7
*> rules: [SR-12.3.7.3-18]
*> portable: unverified
*>---
      *> kb/Work PB791 - NULL is no literal at all (ISO 8.4.3.1.2 Format 8 predefined-address; 8.4.3.10.3 SR1: it may be
      *> used only as a sending operand in an INITIALIZE or a SET statement, as an argument in a program-prototype
      *> CALL, ..., or in a pointer-or-object-reference relation condition; cite.py --check 8.4.3.10.3 "it may be used
      *> only as a sending operand in an INITIALIZE or a SET statement"). A CURRENCY SIGN literal-7 is none of those, so
      *> the one SR1 refusal (COBOL2576) answers it - it used to draw SR22's length rule over the five letters N U L L.
      *> Pinned 2002+: the predefined NULL is a 2002 facility, and at COBOL-85 an undeclared NULL is the undefined user
      *> word (COBOL1639, kb/Work PB1673; witnessed by 8.3.2-COBOL-words/pb1673-null-undeclared-at-85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB791E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS NULL.
       DATA DIVISION.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb791_currency_literal_forms
*> rules: [SR-12.3.7.3-18, SR-12.3.7.3-19, SR-12.3.7.3-23]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB791 - ISO 12.3.7.3 SR18/SR19/SR23/SR26: what a CURRENCY SIGN clause's literals may be.
      *> The CURRENCY SIGN clause's literal-7 is a currency STRING and its literal-8 a one-character currency SYMBOL.
      *> This program is the positive side of the SR18/SR26 screens (the figurative / boolean / numeric / hexadecimal
      *> refusals are the negative corpus, pb791-*): it proves the screens do not over-fire on what the rules admit.
      *>   SR23 (cite.py --check 12.3.7.3 "Literal-7 may have any length"): literal-7 "USD" is a three-character
      *>   string, the symbol "U" is literal-8 (SR27: U is not in the forbidden set), so PICTURE U9.99 edits 1.5 as
      *>   USD1.50 - the symbol is replaced by the whole STRING.
      *>   SR19 NOTE 1 (cite.py --check 12.3.7.3 "the limitations as to which characters are permitted in a currency
      *>   string at compile time do not apply to the alphanumeric or national characters represented by hexadecimal
      *>   literals used as currency strings"): X"2B" is the character '+', which SR23 b forbids in a currency string
      *>   written as an ordinary literal, but a hexadecimal literal-7 is interpreted at runtime as written, so
      *>   PICTURE #9.99 edits 1.5 as +1.50. SR19 itself requires the PICTURE SYMBOL phrase for it (present).
      *>   That NOTE is first in the 2014 text (§2014:12.3.6.2 SR19); §2002:12.2.6.2 SR20b refuses the '+' of a literal-7
      *>   whatever its form (kb/Work PB5595), so this program is accepted from 2014.
      *> What each line proves:
      *>   E1 - the multi-character currency string of an ordinary literal.
      *>   E2 - the hexadecimal literal-7 is accepted and its decoded character is the currency string.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB791POS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN "USD" PICTURE SYMBOL "U"
           CURRENCY SIGN X"2B" PICTURE SYMBOL "#".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC U9.99.
       01  E2 PIC #9.99.
       PROCEDURE DIVISION.
           MOVE 1.5 TO E1
           MOVE 1.5 TO E2
           DISPLAY "E1=[" E1 "]"
           DISPLAY "E2=[" E2 "]"
           GOBACK.
END PROGRAM PB791POS.
*>--- test
*> id: pb791-currency-hexadecimal-literal-7-without-picture-symbol
*> rules: [SR-12.3.7.3-19]
*> portable: unverified
*>---
      *> kb/Work PB791 - ISO 12.3.7.3 SR19: "If literal-7 is an alphanumeric or national literal in hexadecimal format,
      *> the PICTURE SYMBOL phrase shall be present in the CURRENCY SIGN clause" (cite.py --check 12.3.7.3 "If literal-7
      *> is an alphanumeric or national literal in hexadecimal format, the PICTURE SYMBOL phrase shall be present in the
      *> CURRENCY SIGN clause"). X"24" without PICTURE SYMBOL is refused under SR19 - detected on the literal's FORM (the
      *> one hexadecimal-format question, CobolLiteral.IsHexadecimalFormat), since its decoded character '$' cannot
      *> tell the forms apart. The positive side is pb791_currency_literal_forms (the PICTURE SYMBOL form).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB791G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS X"24".
       DATA DIVISION.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb60_currency_sign_bare_implied_dollar
*> rules: [SR-12.3.7.3-22, SR-12.3.7.3-25, AR-15.68.3-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB60 (AR-15.68.3-3) - the bare CURRENCY SIGN "#" clause: 12.3.7.3 r22 makes '#' both string and symbol,
      *> and r25 still IMPLIES the '$' clause (no clause names '$'), so PIC ##,##9.99 edits with '#' (FH) AND
      *> PIC $$,$$9.99 stays legal and edits with '$' (FDL) - the former single-symbol model rejected the '$'
      *> picture as COBOL0808. NUMVAL-C without argument-2 (15.68.3 r3): the unit's ONE explicitly specified
      *> currency string is "#" - "#1,234.56" values 1234.56 and "$1,234.56" does not conform (EC default 0).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB60CURBARE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "#".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FH   PIC ##,##9.99.
       01 FDL   PIC $$,$$9.99.
       01 R    PIC S9(9)V99.
       PROCEDURE DIVISION.
           MOVE 1234.5 TO FH.
           DISPLAY "FH=[" FH "]".
           MOVE 1234.5 TO FDL.
           DISPLAY "FDL=[" FDL "]".
           COMPUTE R = FUNCTION NUMVAL-C("#1,234.56").
           DISPLAY "NVC-HASH=" R.
           COMPUTE R = FUNCTION NUMVAL-C("$1,234.56").
           DISPLAY "NVC-DOLLAR=" R.
           GOBACK.
       END PROGRAM PB60CURBARE.
*>--- test
*> id: pb60_currency_sign_set
*> rules: [SR-12.3.7.3-23, SR-12.3.7.3-25, SR-12.3.7.3-26, SR-12.3.7.3-27, GR-12.3.7.4-13, GR-13.18.40.4-14, AR-15.68.3-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB60 (AR-15.68.3-3) - the CURRENCY SIGN SET and the multi-character currency string. 12.3.7.3 r23:
      *> "If the PICTURE SYMBOL phrase is specified, literal-7 is the currency string and literal-8 is the
      *> associated currency symbol. Literal-7 may have any length"; r25: unless a clause names '$' as
      *> literal-7 or literal-8, "the clause CURRENCY SIGN '$' PICTURE SYMBOL '$' is implied for that source
      *> unit"; 13.18.40.4 GR14: "The first occurrence of the currency symbol adds the number of characters in
      *> the currency string to the size of the item. Each subsequent occurrence of the currency symbol adds
      *> one to the size of the item." Before this landing the binder held ONE symbol and ONE string per unit:
      *> a multi-character literal-7 was refused (COBOL0896 "not yet supported"), a second clause overwrote
      *> the first, and the implied '$' died the moment any clause bound another symbol.
      *> FU:  fixed insertion (13.18.40.5 r5) - PIC U9.99 with "USD" is 7 characters: USD5.25.
      *> FLU: floating insertion (r6a) - PIC UUU9 is 6 characters; the ONE rendered occurrence sits before the
      *>      first nonzero digit ( USD12 / USD123) or, for zero, before the '9' position (  USD0).
      *> FLZ: all-floating (r6b) - a zero value is ALL spaces at the physical width (6); 7 -> "  USD7".
      *> FDL: the r25 implied '$' beside two declared symbols - PIC $$9.99 stays legal:  $1.50.
      *> FG:  the second clause's symbol edits with ITS string: GBP7.
      *> DEEDIT: 12.3.7.4 GR13 - the string is de-edited from a numeric-edited sender (5.25 -> 525 in 9V99;
      *>      the zero image -> 000; USD123 -> 300 by MOVE truncation into 9V99).
      *> GRP: a group image carries the physical width (USD5.25X). BW: BLANK WHEN ZERO blanks the physical width
      *>      (5 spaces for PIC UU9); 42 -> USD42. NG: a fixed '-' before a floating string: "- USD12".
      *> NVC: NUMVAL-C with an explicit multi-character argument-2 (15.68.3 r2) - 1234.56.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB60CURSET.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "U"
           CURRENCY SIGN IS "GBP" WITH PICTURE SYMBOL "G".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FU   PIC U9.99.
       01 FLU  PIC UUU9.
       01 FLZ  PIC UUUU.
       01 FDL   PIC $$9.99.
       01 FG   PIC G9.
       01 N    PIC 9V99.
       01 GRP.
          05 GA PIC U9.99.
          05 GB PIC X VALUE "X".
       01 X8   PIC X(8).
       01 BW   PIC UU9 BLANK WHEN ZERO.
       01 NG   PIC -UUU9.
       01 R    PIC S9(9)V99.
       PROCEDURE DIVISION.
           MOVE 5.25 TO FU.
           DISPLAY "FU=[" FU "]".
           MOVE 12 TO FLU.
           DISPLAY "FLU12=[" FLU "]".
           MOVE 123 TO FLU.
           DISPLAY "FLU123=[" FLU "]".
           MOVE 0 TO FLU.
           DISPLAY "FLU0=[" FLU "]".
           MOVE 0 TO FLZ.
           DISPLAY "FLZ0=[" FLZ "]".
           MOVE 7 TO FLZ.
           DISPLAY "FLZ7=[" FLZ "]".
           MOVE 1.5 TO FDL.
           DISPLAY "FDL=[" FDL "]".
           MOVE 7 TO FG.
           DISPLAY "FG=[" FG "]".
           MOVE FU TO N.
           DISPLAY "DEEDIT-FU=" N.
           MOVE FLU TO N.
           DISPLAY "DEEDIT-FLU0=" N.
           MOVE 123 TO FLU.
           MOVE FLU TO N.
           DISPLAY "DEEDIT-FLU123=" N.
           MOVE 5.25 TO GA.
           MOVE GRP TO X8.
           DISPLAY "GRP=[" X8 "]".
           MOVE 0 TO BW.
           DISPLAY "BW0=[" BW "]".
           MOVE 42 TO BW.
           DISPLAY "BW42=[" BW "]".
           MOVE -12 TO NG.
           DISPLAY "NG=[" NG "]".
           COMPUTE R = FUNCTION NUMVAL-C("USD1,234.56", "USD").
           DISPLAY "NVC=" R.
           GOBACK.
       END PROGRAM PB60CURSET.
