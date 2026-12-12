      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5595-currency-hexadecimal-literal-7-bare-2002
      *> rules: [SR-12.3.7.3-19]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5595 - the CURRENCY SIGN clause without PICTURE SYMBOL, literal-7 written in hexadecimal format. The
      *> rule that such a literal-7 needs the PICTURE SYMBOL phrase first appears in the 2014 text (§2014:12.3.6.2 SR19:
      *> "If literal-7 is an alphanumeric or national literal in hexadecimal format, the PICTURE SYMBOL phrase shall be
      *> present in the CURRENCY SIGN clause"; cite.py --check "§2014:12.3.6.2 SR19" with that quotation: OK). The
      *> 2002 text has no such rule: §2002:12.2.6.2 SR19 asks only that without PICTURE SYMBOL "literal-7 shall consist
      *> of a single character" outside the excluded set, and X"40" is the one character '@' (an ASCII compile-time set).
      *> The refusal at 2014 and 2023 is pb791-currency-hexadecimal-literal-7-without-picture-symbol.
      *> Expected, derived from the picture: PIC @@@9.99 is a floating insertion string of three symbols (the first is
      *> the sign position); the digit positions are the 2nd and 3rd '@' and the 9, so 12.5 is 012.50 and the leading
      *> zero is suppressed with '@' placed immediately left of the first nonzero digit: one space, '@', 12.50.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5595P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS X"40".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC @@@9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12.5 TO E1
           DISPLAY "[" E1 "]"
           GOBACK.
       END PROGRAM PB5595P.
      *>--- test
      *> id: l1_picture_currency_equivalent
      *> rules: [SR-12.3.7.3-20, SR-13.18.40.3-28]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.40.3 SR28 PICTURE clause — "For floating insertion,
      *> when the currency symbol is used as the floating insertion
      *> symbol, all occurrences of the currency symbol within
      *> character-string-1 shall be equivalent characters."
      *>   python scripts/spec/cite.py --check 13.18.40.3 "For floating
      *>   insertion, when the currency symbol is used as the floating
      *>   insertion symbol, all occurrences of the currency symbol
      *>   within character-string-1 shall be equivalent characters."
      *>   -> OK  §2023:13.18.40.3 SR28  (Syntax rules)
      *>
      *> THE SATISFIED DIRECTION. SR28 is a syntax rule, so it has two
      *> legs: source whose occurrences ARE equivalent is conforming
      *> and shall be compiled as one floating insertion string, and
      *> source whose occurrences are NOT equivalent shall be
      *> diagnosed. This fixture is the first leg; the second is
      *> negative/l1-picture-currency-not-equivalent.cob.
      *>
      *> WHAT "EQUIVALENT" MEANS HERE. §2023:13.18.40.3 SR3 sends the
      *> question to §2023:12.3.7.3 SR20 — "In all other cases, compile-time
      *> equivalence to that currency symbol is determined as specified
      *> in 8.1.3, COBOL character repertoire, General rules."
      *> ('W' is a COBOL basic letter, so this is the "all other cases"
      *> arm, not the implementor-defined one.) §2023:8.1.3.2 GR3 then
      *> says "Equivalence of uppercase and lowercase basic letters is
      *> achieved by folding from uppercase to lowercase in accordance
      *> with the case mapping described in Annex C." So 'w' and 'W'
      *> are equivalent characters and PIC wwW9 satisfies SR28.
      *>   cite checks:
      *>   --check 12.3.7.3 "In all other cases, compile-time
      *>     equivalence to that currency symbol is determined as
      *>     specified in 8.1.3, COBOL character repertoire, General
      *>     rules."   -> OK  §2023:12.3.7.3 SR20
      *>   --check 8.1.3.2 "Equivalence of uppercase and lowercase
      *>     basic letters is achieved by folding from uppercase to
      *>     lowercase in accordance with the case mapping described in
      *>     Annex C."   -> OK  §2023:8.1.3.2 GR3b
      *>
      *> THE EDITED IMAGE, DERIVED. Being equivalent, the three
      *> occurrences form ONE floating insertion string (§2023:13.18.40.5
      *> editing rule 6: "Floating insertion editing is indicated by
      *> specifying a string of at least two identical floating
      *> insertion editing symbols"), whose second symbol "represents
      *> the leftmost limit of the numeric data that may be stored in
      *> the item". Positions 2, 3 and the trailing '9' at position 4
      *> are therefore the three digit positions; 12 aligns as 012.
      *> Rule 6a places a single occurrence of the replacement
      *> character immediately preceding the first nonzero numeric
      *> character — the '1' at position 3 — so the currency character
      *> lands at position 2 and "any character positions preceding
      *> this insertion character will contain the space character".
      *> The inserted character is the currency STRING literal-7, which
      *> §2023:12.3.7.3 SR23 distinguishes from the picture SYMBOL
      *> literal-8, and literal-7 here is "W". Hence [ W12] — and the
      *> all-uppercase control PIC WWW9 shall give the same four
      *> characters, which is what equivalence MEANS.
      *>   --check 12.3.7.3 "If the PICTURE SYMBOL phrase is specified,
      *>     literal-7 is the currency string and literal-8 is the
      *>     associated currency symbol."   -> OK  §2023:12.3.7.3 SR23
      *>
      *> EDITIONS. CURRENCY SIGN ... WITH PICTURE SYMBOL enters at
      *> COBOL-2002, so 'w'/'W' equivalence is first exercisable there;
      *> the 2002 leg is tests/conformance/2002/
      *> l1_picture_currency_equivalent_2002.cob. At COBOL-85 the only
      *> currency symbol is '$' and every occurrence of it is the same
      *> character, so SR28 has no distinguishable 85 leg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PCEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "W" WITH PICTURE SYMBOL "W".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MIX PIC wwW9.
       01 WS-UPP PIC WWW9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12 TO WS-MIX.
           MOVE 12 TO WS-UPP.
           DISPLAY "MIX=[" WS-MIX "]".
           DISPLAY "UPP=[" WS-UPP "]".
           GOBACK.
       END PROGRAM L1PCEQ.
      *>--- test
      *> id: pb5707-currency-picture-symbol-literal-8-repeated
      *> rules: [SR-12.3.7.3-21]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5707. §2023:12.3.7.3 SR21: "No two CURRENCY SIGN clauses within a single source unit shall specify
      *> equivalent currency symbols unless they specify identical currency strings" (§2014:12.3.6.2 SR21 the same;
      *> cite.py --check: OK), so two clauses naming "U" with the identical string "USD" are legal. COBOL-2002 adds
      *> "No two occurrences of literal-8 may be the same value" (§2002:12.2.6.2 SR22; cite.py --check: OK) and
      *> refuses the second clause (the diagnostics file of this id).
      *> Expected, derived from the picture: as pb5707-currency-picture-symbol-national-literal-8, " USD12.50".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5707R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "U"
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC UU99.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12.5 TO E
           DISPLAY "[" E "]"
           GOBACK.
       END PROGRAM PB5707R.
      *>--- test
      *> id: pb6162_currency_case_partners_distinct_2002
      *> rules: [SR-12.3.7.3-21, SR-13.18.40.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB6162. Two CURRENCY SIGN clauses whose PICTURE
      *> SYMBOLs are 'é' and 'É', bound to different strings, at
      *> COBOL 2002. The 2002 rule is "No two occurrences of literal-8
      *> may be the same value" (§2002:12.2.6.2 SR22), and 'é' and 'É'
      *> are two values: 2002 has no counterpart of 2014's grant of an
      *> equivalence for a character outside the COBOL repertoire
      *> (§2014:12.3.6.2 SR20; kb/Work PB6130), and its rule that a
      *> lowercase-letter currency symbol "is treated as its uppercase
      *> equivalent" (§2002:12.2.6.3 GR13) reaches the letters of the
      *> Annex D mapping only, which hold no 'é'. So the program is
      *> legal and each symbol inserts its own string: 1.5 edits under
      *> 9.99 as 1.50, preceded by EUR for 'é' and USD for 'É'. From
      *> 2014 the two symbols are equivalent and the same program is
      *> refused (l1c06-currency-non-cobol-equivalent-rebound).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6162D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "é"
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "É".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LO PIC é9.99.
       01 WS-UP PIC É9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1.5 TO WS-LO WS-UP.
           DISPLAY "LO=[" WS-LO "]".
           DISPLAY "UP=[" WS-UP "]".
           GOBACK.
       END PROGRAM PB6162D.
      *>--- test
      *> id: pb5647-currency-bare-long-s-85
      *> rules: [SR-12.3.7.3-22, DOC-A.1-44]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB5647 - the bare CURRENCY SIGN form with LATIN SMALL LETTER LONG S (U+017F). §1985:VI.4.5.4 GR11
      *> excludes the uppercase letters A, B, C, D, P, R, S, V, X, Z and the lowercase letters a through z (cite.py
      *> --check "§1985:VI.4.5.4 GR11" with that quotation); §2002:12.2.6.2 SR19 excludes the letters "or their lowercase
      *> equivalents". U+017F is neither a basic letter nor one of a through z, so it is a legal symbol in both editions,
      *> and in a PICTURE it is the symbol, not the sign symbol S. From 2014 it is refused
      *> (l1c06-currency-long-s-prohibited).
      *> Expected, derived from the picture: PIC ſſ9.99 is a floating insertion string, the currency string is the
      *> symbol itself, so 12.5 shows as ſ12.50.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5647B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "ſ".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC ſſ9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12.5 TO WS-X
           DISPLAY "X=[" WS-X "]"
           EXIT PROGRAM.
       END PROGRAM PB5647B.
      *>--- test
      *> id: pb1920-currency-string-refused-symbol-stands
      *> rules: [SR-12.3.7.3-23]
      *> portable: unverified
      *>---
      *> ISO §2023:12.3.7.3 SR23b - literal-7 "may consist of any characters
      *> from the computer's coded character set except for the digits 0
      *> through 9 ...", so "E1" is refused (COBOL0890). The PICTURE
      *> SYMBOL phrase (2002) still names '#', a valid literal-8 (SR26,
      *> SR27), so #9.99 below is the numeric-edited PICTURE the program
      *> means: the clause's one diagnostic stands alone, with no
      *> COBOL0808 / COBOL0819 cascade reading '#' as an invalid PICTURE
      *> character (kb/Work PB1920).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1920CS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "E1" WITH PICTURE SYMBOL "#".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC #9.99.
       PROCEDURE DIVISION.
           MOVE 1.5 TO A
           DISPLAY A
           STOP RUN.
      *>--- test
      *> id: pb5595-currency-hexadecimal-string-digits-2002
      *> rules: [SR-12.3.7.3-23]
      *> portable: unverified
      *>---
      *> kb/Work PB5595 - the currency string X"3132" (the digits 12) in hexadecimal format. §2002:12.2.6.2 SR20b (cite.py
      *> --check "§2002:12.2.6.2 SR20" with the quotation "may consist of any characters from the computer's coded
      *> character set except for the digits 0 through 9": OK) refuses a digit in literal-7 whatever its form; the
      *> hexadecimal exemption is the NOTE of §2014:12.3.6.2 SR19, absent from the 2002 text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5595G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN X"3132" WITH PICTURE SYMBOL "#".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC #9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 2.5 TO E1
           DISPLAY "[" E1 "]"
           STOP RUN.
      *>--- test
      *> id: pb5595-currency-hexadecimal-string-digits-2014
      *> rules: [SR-12.3.7.3-23]
      *> accept: [2014, 2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB5595 - the currency string X"3132" (the digits 12) in hexadecimal format. §2002:12.2.6.2 SR20b (cite.py
      *> --check "§2002:12.2.6.2 SR20" with the quotation "may consist of any characters from the computer's coded
      *> character set except for the digits 0 through 9": OK) refuses a digit in literal-7 whatever its form; the
      *> hexadecimal exemption is the NOTE of §2014:12.3.6.2 SR19, absent from the 2002 text.
      *> From 2014 the string is used as written: PIC #9.99 of 2.5 is the string 12, then 2.50: 122.50.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5595H.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN X"3132" WITH PICTURE SYMBOL "#".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC #9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 2.5 TO E1
           DISPLAY "[" E1 "]"
           STOP RUN.
      *>--- test
      *> id: l1c30_alphabet_named_locale_format_order
      *> rules: [SR-12.3.7.3-24, GR-12.3.7.4-7]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> ISO §2023:12.3.7.4 GR7d.2, e), k) 1.-2. — alphabet operands
      *> CLAUSE ORDER (kb/Work PB1558; lane misc-p30): §2023:5.2.1 - clauses
      *> "shall be written ... in the sequence given in the general
      *> format"; §2023:12.3.7.2 puts alphabet-name-clause BEFORE the
      *> LOCALE clause (rendered PDF p290), so SR24's locale-name-2
      *> is necessarily a FORWARD reference. The compiler bound the
      *> clauses in source order and refused it (COBOL1664 'no
      *> LOCALE clause is in scope'); it now resolves locale-names
      *> after the whole paragraph is bound.
      *> THE RULES (GR7 d) 2. and its sibling items, in row
      *> GR-12.3.7.4-7 since kb/Work PB55; its i)
      *> code-name, f)/g)/h) UCS-4/UTF-8/UTF-16 and e) unnamed-locale
      *> legs are pinned by existing goldens - see the lane report):
      *>   cite.py --check 12.3.7.4 "If the NATIONAL phrase is
      *>     specified, the native national coded character set and
      *>     native national collating sequence are referenced"
      *>     -> OK §2023:12.3.7.4 GR7  (GR7 d) 2.)
      *>   cite.py --check 12.3.7.4 "the collating sequence identified
      *>     is defined by the locale referenced by locale-name-2 when
      *>     specified" -> OK §2023:12.3.7.4 GR7  (GR7 e))
      *>   cite.py --check 12.3.7.4 "when specified in the NATIONAL
      *>     phrase, a national collating sequence is identified"
      *>     -> OK §2023:12.3.7.4 GR7  (GR7 e))
      *>   cite.py --check 12.3.7.4 "The ordinal number of a character
      *>     within the native character set, if the literal is
      *>     numeric." -> OK §2023:12.3.7.4 GR7 1.  (GR7 k) 1. a.)
      *>   cite.py --check 12.3.7.4 "each character in the literal,
      *>     starting with the leftmost character, is assigned
      *>     successive ascending positions in the collating sequence
      *>     being specified" -> OK §2023:12.3.7.4 GR7 1.  (GR7 k) 1. b.)
      *>   cite.py --check 12.3.7.4 "The order in which the literals
      *>     appear in the ALPHABET clause specifies, in ascending
      *>     sequence, the ordinal number of the character within the
      *>     collating sequence being specified." -> OK §2023:12.3.7.4 GR7 2.
      *>   cite.py --check 15.70.1 "The ORD function returns an integer
      *>     value that is the ordinal position of argument-1 in the
      *>     program collating sequence." -> OK §2023:15.70.1
      *>   (cite.py labels list items by their parent, PB1554.)
      *> Native ordinals (docs/CONFORMANCE.md DOC-A.1-8, GR6): ordinal
      *> n is UTF-16 code unit n-1, so ordinal 36 is "#" (X"23").
      *> PROGRAM L1C30F: PCS FOR ALPHANUMERIC IS LA, FOR NATIONAL IS LN.
      *>   LA IS "C" "QM" 36 -> k2 order, k1b "QM" = Q then M, k1a 36 =
      *>   "#": positions C=1 Q=2 M=3 #=4 (§2023:15.70.4 RV1 reads them):
      *>     ORD("C")=1 ORD("Q")=2 ORD("M")=3 ORD("#")=4
      *>       -> ORD-C=00001 ORD-Q=00002 ORD-M=00003 ORD-H=00004
      *>     "Q" < "M" under LA (native: N)        -> Q-LT-M=Y
      *>   LN FOR NATIONAL IS LOCALE US (US IS "en-US"): a NATIONAL
      *>   collating sequence defined by that locale. Every CLDR locale
      *>   orders letters before case, so N"a" < N"B" (native: U+0061
      *>   > U+0042, N)                              -> LOC Na-LT-NB=Y
      *> PROGRAM L1C30G (sibling, own OBJECT-COMPUTER): PCS FOR
      *> NATIONAL IS NN, NN FOR NATIONAL IS NATIVE: code-unit order.
      *>     N"a" < N"B"? U+0061 > U+0042        -> NAT Na-LT-NB=N
      *>     ORD(N"A") = native ordinal 66 (§2023:15.70.4 RV2)
      *>                                        -> NAT ORD-NA=00066
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C30F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS LA
                                      FOR NATIONAL IS LN.
       SPECIAL-NAMES.
           ALPHABET LA IS "C" "QM" 36
           ALPHABET LN FOR NATIONAL IS LOCALE US
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R    PIC 9(5).
       01 W-Q  PIC X VALUE "Q".
       01 W-M  PIC X VALUE "M".
       01 W-NL PIC N VALUE N"a".
       01 W-NU PIC N VALUE N"B".
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION ORD("C")
           DISPLAY "ORD-C=" R
           COMPUTE R = FUNCTION ORD("Q")
           DISPLAY "ORD-Q=" R
           COMPUTE R = FUNCTION ORD("M")
           DISPLAY "ORD-M=" R
           COMPUTE R = FUNCTION ORD("#")
           DISPLAY "ORD-H=" R
           IF W-Q < W-M
               DISPLAY "Q-LT-M=Y"
           ELSE
               DISPLAY "Q-LT-M=N"
           END-IF
           IF W-NL < W-NU
               DISPLAY "LOC Na-LT-NB=Y"
           ELSE
               DISPLAY "LOC Na-LT-NB=N"
           END-IF
           CALL "L1C30G"
           STOP RUN.
       END PROGRAM L1C30F.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C30G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NN.
       SPECIAL-NAMES.
           ALPHABET NN FOR NATIONAL IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R    PIC 9(5).
       01 W-NL PIC N VALUE N"a".
       01 W-NU PIC N VALUE N"B".
       PROCEDURE DIVISION.
       MAIN.
           IF W-NL < W-NU
               DISPLAY "NAT Na-LT-NB=Y"
           ELSE
               DISPLAY "NAT Na-LT-NB=N"
           END-IF
           COMPUTE R = FUNCTION ORD(N"A")
           DISPLAY "NAT ORD-NA=" R
           GOBACK.
       END PROGRAM L1C30G.
      *>--- test
      *> id: pb5595-currency-hexadecimal-literal-8-2002
      *> rules: [SR-12.3.7.3-26]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5595 - the PICTURE SYMBOL literal-8 written in hexadecimal format. §2014:12.3.6.2 SR26: "It shall be
      *> neither a figurative constant nor a hexadecimal literal" (cite.py --check "§2014:12.3.6.2 SR26" with that
      *> quotation: OK) first appears in the 2014 text. §2002:12.2.6.2 SR22: "Literal-8 shall be an alphanumeric literal
      *> consisting of a single character. It shall not be a figurative constant." names no hexadecimal form, so
      *> X"40", the one character '@' (an ASCII compile-time set), is a legal literal-8 at 2002. The refusal at 2014
      *> and 2023 is pb791-currency-hexadecimal-literal-8.
      *> Expected, derived from the picture: PIC @@9.99 is a floating insertion string of two symbols; the digit
      *> positions are the 2nd '@' and the 9, so 12.5 is 12.50, and the currency STRING "EUR" is placed immediately left
      *> of the first nonzero digit: EUR12.50.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5595Q.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN "EUR" WITH PICTURE SYMBOL X"40".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC @@9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12.5 TO E1
           DISPLAY "[" E1 "]"
           GOBACK.
       END PROGRAM PB5595Q.
      *>--- test
      *> id: pb5707-currency-picture-symbol-national-literal-8
      *> rules: [SR-12.3.7.3-26]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5707. §2014:12.3.6.2 SR26: "Literal-8 shall be an alphanumeric or national literal consisting of a
      *> single character" (§2023:12.3.7.3 SR26 the same; cite.py --check: OK), so N"U" is a legal PICTURE SYMBOL.
      *> COBOL-2002 asks an alphanumeric one (§2002:12.2.6.2 SR22: "Literal-8 shall be an alphanumeric literal
      *> consisting of a single character"; cite.py --check: OK) and refuses it (the diagnostics file of this id).
      *> Expected, derived from the picture: PIC UU99.99 floats U; its first U is the symbol only, so the integer
      *> digits are the second U and the two 9s: 12.5 is 012.50, the zero is suppressed, and the currency string USD
      *> stands immediately left of the first digit shown, in the symbol's place: " USD12.50".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5707N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL N"U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC UU99.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12.5 TO E
           DISPLAY "[" E "]"
           GOBACK.
       END PROGRAM PB5707N.
      *>--- test
      *> id: pb5647-currency-picture-symbol-long-s-2002
      *> rules: [SR-12.3.7.3-27, DOC-A.1-44]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5647 - §2002:12.2.6.2 SR23: "Literal-8 may be any character from the computer's coded character set
      *> except for the following ... b) alphabetic characters A, B, C, D, E, N, P, R, S, V, X, Z, or their lowercase
      *> equivalents" (cite.py --check "§2002:12.2.6.2 SR23" with the quotation: OK). Equivalence of case is, in the 2002
      *> text, between COBOL basic letters (§2002:8.1.2.1 GR3, the Annex D mapping); LATIN SMALL LETTER LONG S (U+017F)
      *> is no basic letter, so it is not the lowercase equivalent of S and is a legal PICTURE SYMBOL. From 2014 the
      *> implementor specifies the prohibited additional characters (§2014:8.1.1) and U+017F is refused
      *> (l1c06-currency-long-s-prohibited, DOC-A.1-44).
      *> Expected, derived from the picture: PIC ſſ9.99 holds the symbol twice (floating insertion); the digit positions
      *> are the second symbol and the 9, so 12.5 is 12.50 and the currency STRING "EUR" is placed immediately left of
      *> the first nonzero digit: EUR12.50.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5647P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "ſ".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC ſſ9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12.5 TO WS-X
           DISPLAY "X=[" WS-X "]"
           GOBACK.
       END PROGRAM PB5647P.
