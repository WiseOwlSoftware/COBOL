      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb528_picture_composition_legal_85
      *> rules: [SR-13.18.40.3-2, SR-13.18.40.3-16, SR-13.18.40.3-18, SR-13.18.40.3-19, SR-13.18.40.3-21, SR-13.18.40.3-24, SR-13.18.40.3-26, 1985-SR-IV.4.2.2.3-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB528 - THE DRIFT TEST OVER THE LEGAL SHAPES. Closing the 13.18.40.3 composition gap means
      *> writing down prohibitions, and a prohibition written one symbol too wide REJECTS LEGAL SOURCE, which
      *> is worse than the under-rejection it replaces. Every entry here is a shape the standard permits and
      *> the validator must keep permitting; each is MOVEd through and DISPLAYed, so a wrong ACCEPT/REJECT and
      *> a wrong RENDER are both visible. The composition rules are syntax rules of every edition from 1985,
      *> so 85 is the sharpest edition to pin them at.
      *>
      *> L01 ZZ9 with 12 - 13.18.40.5 rule 7 a: the replacement character (space, for 'Z') goes into every
      *>     position preceding the first nonzero numeric character. The value in three digit positions is
      *>     012, so position 1 is a leading zero and position 2 is the first nonzero => " 12".
      *> L02 99PP with 1200 - 13.18.40.4 GR14 'P': the assumed point is "to the right of the string of 'P's
      *>     if they indicate the rightmost digit positions", and 'P' "is not counted in the size of the
      *>     item". Two stored digits, scale -2, algebraic value 12 x 10^2 => "12".
      *> L03 PP99 with 0.0012 - the same rule's other leg: the point is to the LEFT of a leftmost 'P' string,
      *>     so the scale is 4 and the two stored digits are 12 => "12".
      *> L04 S999 SIGN IS LEADING SEPARATE with -12 - SR18's legal shape; 13.18.52 puts the sign in its own
      *>     leading position => "-012".
      *> L05 99PPV with 1200 - SR19's "immediately follow the last symbol 'P'" leg; the V restates the point
      *>     GR14 already implies, so the image is L02's => "12".
      *> L06 VPP99 with 0.0012 - SR19's "immediately precede the first symbol 'P'" leg => "12".
      *> L07 ***9 with 7 - rule 7's asterisk replacement over the leading zeros of 0007 => "***7".
      *> L08 $999+ with -12 - SR26's "leftmost symbol" currency leg beside a trailing sign; Table 8 renders a
      *>     '+' over a negative value as '-' => "$012-".
      *> L09 $$$9.99 with 12.34 - rule 6 a floating insertion: a single '$' immediately precedes the first
      *>     nonzero numeric character, spaces before it. Three '$' give two digit positions, plus the '9'
      *>     and the two fraction digits; 012.34 suppresses the leading 0 => " $12.34".
      *> L10 +$$99 with 12 - SR26's "optionally preceded by one of the symbols '+' or '-'". The two '$' are a
      *>     floating string (one digit position); 012 suppresses the leading 0 and floats the '$' => "+ $12".
      *> (No L11: SR26's rightmost-currency leg, 999$+, is a COBOL-2002 addition, §2002:13.16.38.2 SR23; at
      *>     COBOL-85 the currency symbol is leftmost, §1985:VI.5.9.5 GR6, kb/Work PB5175.)
      *> L12 ++ with 1 - SR12 a's second bullet made concrete: two occurrences of '+' ARE a picture, and rule
      *>     6 makes them a floating string of one digit position => "+1".
      *> L13 999.99CR with -12.34 - Table 8: 'CR' over a negative value renders CR => "012.34CR".
      *> L14 ZZZ,ZZ9.99 with 1234.5 - rule 7's "Any of the simple insertion editing symbols embedded in this
      *>     string ... are part of the string": the comma is inside the suppression string => "  1,234.50".
      *> L15 XXBXX with "ABCD" - rule 3 simple insertion of the space => "AB CD".
      *> L16 9,999 with 1234 => "1,234".
      *> L17 -999 with -12 - Table 8's '-' over a negative value => "-012".
      *> L18 999- with -12 => "012-".
      *> L19 9V9 with 1.2 - category numeric; 'V' is not counted in the size => "12".
      *> L20 $$$$PP - DECLARED ONLY, because it is the shape SR16 is measured against: its digit positions are
      *>     the FLOATING CURRENCY occurrences plus the 'P's (13.18.40.4 GR14), so the 'P' string really is at
      *>     the rightmost digit positions even though no '9', 'Z' or '*' appears (kb/Work PB155).
      *> L21 S9(5) - SR18 with a repeat factor, the shape PB528's SR22 leg pairs with.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB528LGL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L01 PIC ZZ9.
       01 L02 PIC 99PP.
       01 L03 PIC PP99.
       01 L04 PIC S999 SIGN IS LEADING SEPARATE.
       01 L05 PIC 99PPV.
       01 L06 PIC VPP99.
       01 L07 PIC ***9.
       01 L08 PIC $999+.
       01 L09 PIC $$$9.99.
       01 L10 PIC +$$99.
       01 L12 PIC ++.
       01 L13 PIC 999.99CR.
       01 L14 PIC ZZZ,ZZ9.99.
       01 L15 PIC XXBXX.
       01 L16 PIC 9,999.
       01 L17 PIC -999.
       01 L18 PIC 999-.
       01 L19 PIC 9V9.
       01 L20 PIC $$$$PP.
       01 L21 PIC S9(5).
       01  L04-E PIC +999.
       01  L19-E PIC Z9.9.
       01  L02-E PIC ZZZ9.
       01  L03-E PIC .9999.
       01  L06-E PIC .9999.
       01  L05-E PIC ZZZ9.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE 12 TO L01
           MOVE 1200 TO L02
           MOVE 0.0012 TO L03
           MOVE -12 TO L04
           MOVE 1200 TO L05
           MOVE 0.0012 TO L06
           MOVE 7 TO L07
           MOVE -12 TO L08
           MOVE 12.34 TO L09
           MOVE 12 TO L10
           MOVE 1 TO L12
           MOVE -12.34 TO L13
           MOVE 1234.5 TO L14
           MOVE "ABCD" TO L15
           MOVE 1234 TO L16
           MOVE -12 TO L17
           MOVE -12 TO L18
           MOVE 1.2 TO L19
           DISPLAY "L01=[" L01 "]"
           MOVE L02 TO L02-E
           DISPLAY "L02=[" L02-E "]"
           MOVE L03 TO L03-E
           DISPLAY "L03=[" L03-E "]"
           MOVE L04 TO L04-E
           DISPLAY "L04=[" L04-E "]"
           MOVE L05 TO L05-E
           DISPLAY "L05=[" L05-E "]"
           MOVE L06 TO L06-E
           DISPLAY "L06=[" L06-E "]"
           DISPLAY "L07=[" L07 "]"
           DISPLAY "L08=[" L08 "]"
           DISPLAY "L09=[" L09 "]"
           DISPLAY "L10=[" L10 "]"
           DISPLAY "L12=[" L12 "]"
           DISPLAY "L13=[" L13 "]"
           DISPLAY "L14=[" L14 "]"
           DISPLAY "L15=[" L15 "]"
           DISPLAY "L16=[" L16 "]"
           DISPLAY "L17=[" L17 "]"
           DISPLAY "L18=[" L18 "]"
           MOVE L19 TO L19-E
           DISPLAY "L19=[" L19-E "]"
           EXIT PROGRAM.
       END PROGRAM PB528LGL.
      *>--- test
      *> id: pb6162_currency_case_partner_refused
      *> rules: [SR-13.18.40.3-2, SR-13.18.40.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB6162. Under CURRENCY SIGN IS "é", the PICTURE
      *> É9.99 is refused at COBOL-85 and COBOL 2002: 'É' is neither
      *> the currency symbol nor a PICTURE symbol, because neither
      *> edition makes it equivalent to 'é'. 1985: "All other
      *> lowercase letters are not equivalent to their corresponding
      *> uppercase representations" (§1985:VI.5.9.3 SR3); 2002 has no
      *> counterpart of 2014's grant (§2014:12.3.6.2 SR20). From 2014
      *> the implementor's equivalence (DOC-A.1-43) admits it
      *> (l1c06_currency_non_cobol_symbols).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6162R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "é".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-UP PIC É9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
      *>--- test
      *> id: pb5175-trailing-currency
      *> rules: [SR-13.18.40.3-26]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5175 - 13.18.40.3 SR26: the currency symbol is the leftmost symbol, optionally preceded by + or -,
      *> "or the rightmost symbol in character-string-1, optionally followed by one of the symbols '+', '-', 'CR', or
      *> 'DB'" (cite.py: OK; 2002 13.16.38.2 SR23 first). 12 in 999$ is 012$; -12 in +999$ is -012$; -12 in 999$CR
      *> is 012$CR; 12 in $999 is $012.
      *> conformance:pb5175-trailing-currency-85 is the refused side at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5175TA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC 999$.
       01  E2 PIC +999$.
       01  E3 PIC 999$CR.
       01  C1 PIC $999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 12 TO E1.
           DISPLAY "[" E1 "]".
           MOVE -12 TO E2.
           DISPLAY "[" E2 "]".
           MOVE -12 TO E3.
           DISPLAY "[" E3 "]".
           MOVE 12 TO C1.
           DISPLAY "[" C1 "]".
           GOBACK.
       END PROGRAM PB5175TA.
      *>--- test
      *> id: pb5175-trailing-currency-85
      *> rules: [SR-13.18.40.3-26]
      *> portable: unverified
      *>---
      *> kb/Work PB5175 - 1985:VI.5.9.5 GR6: "The currency symbol must be the leftmost character position to be
      *> counted in the size of the item except that it can be preceded by either a '+' or a '-' symbol." (cite.py: OK).
      *> The 1985 chart (VI.5.9.6) has one non-floating cs row, the leading one. COBOL-2002 adds the trailing place,
      *> "the rightmost symbol in character-string-1" (2002 13.16.38.2 SR23, 13.18.40.3 SR26).
      *> PIC 999$ puts the currency symbol last: refused COBOL1935 at 85.
      *> conformance:pb5175-trailing-currency is the accepted side from COBOL-2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5175TC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC 999$.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NOT REACHED".
           STOP RUN.
      *>--- test
      *> id: pb5175-trailing-currency-cr-85
      *> rules: [SR-13.18.40.3-26]
      *> portable: unverified
      *>---
      *> kb/Work PB5175 - 1985:VI.5.9.5 GR6: "The currency symbol must be the leftmost character position to be
      *> counted in the size of the item except that it can be preceded by either a '+' or a '-' symbol." (cite.py: OK).
      *> The 1985 chart (VI.5.9.6) has one non-floating cs row, the leading one. COBOL-2002 adds the trailing place,
      *> "the rightmost symbol in character-string-1" (2002 13.16.38.2 SR23, 13.18.40.3 SR26).
      *> PIC 999$CR puts it before CR, after the digits: refused COBOL1935 at 85.
      *> conformance:pb5175-trailing-currency is the accepted side from COBOL-2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5175TR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC 999$CR.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NOT REACHED".
           STOP RUN.
      *>--- test
      *> id: pb530_picture_floating_anchor_85
      *> rules: [SR-13.18.40.3-27, SR-13.18.40.3-29, 1985-GR-VI.5.9.5-9]
      *> accept: [85]
      *>---
      *> kb/Work PB530 - !! THE COMPLEMENT OF SR29 ("For floating insertion, at least one insertion symbol
      *> shall be specified to the left of the decimal point position"): the shapes the new rule must NEVER
      *> refuse, each with the image 13.18.40.5 rules 6 and 7 derive for it. A prohibition written one symbol
      *> too wide rejects legal source, which is worse than the under-rejection it replaces - so every entry
      *> here both BINDS and EDITS, and the .out is the proof. SR29 is edition-invariant (FORMAT 1, no
      *> edition-varying element), so the 85 leg is the whole rule; the negative sibling
      *> negative/pb530-picture-floating-left-of-point rejects at all four editions.
      *>
      *> A01 $$.$$ with 1.5 - rule 6 b, the string SPANS the point ("represent all of the numeric character
      *>     positions by the same insertion symbol"), so its leftmost symbol is left of the point and the
      *>     rule is satisfied. Four '$' = three digit positions (the leftmost is the float limit, rule 6),
      *>     one left of the point and two right; 1.50 is nonzero, so the result "is the same as if the
      *>     floating insertion editing were defined only to the left of the decimal point position" and the
      *>     single replacement character is placed immediately preceding the first nonzero digit => "$1.50".
      *> A02 $$.99 with 1.5 - the string is wholly left of the point; one digit position there => "$1.50".
      *> A03 $$$$ with 12 - NO decimal point position is written at all, so every symbol is left of it (the
      *>     assumed point follows the last symbol). Three digit positions, value 012: the leading zero's
      *>     position takes the space and the '$' immediately precedes the first nonzero digit => " $12".
      *> A04 $$V99 with 1.5 - the IMPLIED point, with the string to its left. 'V' is not counted in the size
      *>     (13.18.40.4 GR14), so the item is four characters: "$1" then the two fraction digits => "$150".
      *> A05 ++.++ with -1.5 - the floating-SIGN leg of A01. Table 9: the symbol '+' renders '-' over a
      *>     negative value => "-1.50".
      *> A06 $$$PP with 1500 - a TRAILING 'P' string puts the assumed decimal point to its RIGHT (13.18.40.4
      *>     GR14), so the floating string is left of it. The 'P's are not counted in the size but are counted
      *>     in the digit positions, so 1500 is held as 15 scaled by 100 in a three-character item => "$15".
      *> A07 .ZZ with 0.5 - !! ZERO SUPPRESSION IS NOT FLOATING INSERTION. SR29 names floating insertion
      *>     alone and the standard states no analogue for 'Z' or '*', so this stays legal and renders its
      *>     two fraction digits => ".50". This entry is what keeps the new rule from being widened to
      *>     13.18.40.5 rule 7 by a later reader.
      *> A08 .99 with 0.5 - no floating insertion at all: SR29 has nothing to say => ".50".
      *> A09 +$$$ with 12 - NOTE 5 of SR27 names this string VALID by name ("the picture character-string
      *>     +$$$ is valid, but ... +++$$$ is invalid"), and the invalid half is the negative sibling
      *>     negative/pb530-picture-precedence-residue. The lone '+' is FIXED insertion (13.18.40.5 rule 5,
      *>     one occurrence is not a string) and the three '$' are the ONE floating string, two digit
      *>     positions: 12 is nonzero in both, so the replacement character sits immediately left => "+$12".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB530ANC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A01 PIC $$.$$.
       01 A02 PIC $$.99.
       01 A03 PIC $$$$.
       01 A04 PIC $$V99.
       01 A05 PIC ++.++.
       01 A06 PIC $$$PP.
       01 A07 PIC .ZZ.
       01 A08 PIC .99.
       01 A09 PIC +$$$.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE 1.5 TO A01
           MOVE 1.5 TO A02
           MOVE 12 TO A03
           MOVE 1.5 TO A04
           MOVE -1.5 TO A05
           MOVE 1500 TO A06
           MOVE 0.5 TO A07
           MOVE 0.5 TO A08
           MOVE 12 TO A09
           DISPLAY "A01=[" A01 "]"
           DISPLAY "A02=[" A02 "]"
           DISPLAY "A03=[" A03 "]"
           DISPLAY "A04=[" A04 "]"
           DISPLAY "A05=[" A05 "]"
           DISPLAY "A06=[" A06 "]"
           DISPLAY "A07=[" A07 "]"
           DISPLAY "A08=[" A08 "]"
           DISPLAY "A09=[" A09 "]"
           EXIT PROGRAM.
       END PROGRAM PB530ANC.
      *>--- test
      *> id: l1-picture-currency-not-equivalent
      *> rules: [SR-13.18.40.3-28]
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
      *> THE VIOLATED LEG. SR28 is a syntax rule, so source that breaks
      *> it is not a conforming source program and the compiler owes a
      *> diagnostic. The satisfied leg is
      *> conformance-suite/cases/12.3.7-SPECIAL-NAMES/l1_picture_currency_equivalent.cob and
      *> its 2002 twin.
      *>
      *> HOW TWO NON-EQUIVALENT CURRENCY SYMBOLS ARE OBTAINED. The
      *> CURRENCY SIGN clause below makes 'W' a currency symbol, and
      *> §2023:12.3.7.3 SR25 keeps '$' one as well: "If a source unit does
      *> not contain a CURRENCY SIGN clause that specifies '$' as the
      *> currency symbol (either as literal-7 or literal-8), the clause
      *> CURRENCY SIGN '$' PICTURE SYMBOL '$' is implied for that
      *> source unit."
      *>   python scripts/spec/cite.py --check 12.3.7.3 "If a source
      *>   unit does not contain a CURRENCY SIGN clause that specifies
      *>   '$' as the currency symbol (either as literal-7 or
      *>   literal-8), the clause CURRENCY SIGN '$' PICTURE SYMBOL '$'
      *>   is implied for that source unit."
      *>   -> OK  §2023:12.3.7.3 SR25  (Syntax rules)
      *> So PIC $$W9 is a floating insertion string of THREE currency
      *> symbols, '$', '$' and 'W'. '$' is a basic special character
      *> and 'W' a basic letter, and no case folding relates them
      *> (§2023:8.1.3.2 GR3 folds letters only), so they are not equivalent
      *> characters and SR28 is violated.
      *>
      *> ⛔ AT THE reject-at EDITIONS, SR28 IS THE ONLY GROUND ON
      *> WHICH THIS PROGRAM CAN BE REJECTED — which is what keeps the
      *> fixture honest (see EDITIONS below for the 85 measurement):
      *>   SR27  forbids more than one string of two or more currency
      *>         symbols; '$$W' is ONE such string, so SR27 is met.
      *>   SR26  requires the currency symbol to be leftmost (or
      *>         rightmost) in character-string-1 for fixed editing
      *>         sign control; here it is leftmost.
      *>   GR13 a) of §2023:13.18.40.4 is satisfied — "at least two
      *>         identical symbols from the set '+', '-', currency
      *>         symbol" — so the entry is a well-formed
      *>         numeric-edited item apart from SR28.
      *>   SR27 of §2023:12.3.7.3 permits 'W' as literal-8: it is not a
      *>         digit and not one of A, B, C, D, E, N, P, R, S, V, X,
      *>         Z or the space.
      *>
      *> EDITIONS. CURRENCY SIGN ... WITH PICTURE SYMBOL enters at
      *> COBOL-2002, so the construct SR28 governs is only reachable
      *> from 2002 onward and the reject-at header names 2002, 2014 and
      *> 2023 only. MEASURED at --std 85 (not a reject-at edition, so
      *> the runner gates nothing on it): this source is rejected on
      *> BOTH grounds — COBOL0808 for SR28 first, then COBOL0893
      *> for the COBOL-2002 clause gate. 85 is therefore left out
      *> because its rejection does not DISCRIMINATE SR28, not because
      *> SR28 stops applying there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PCNE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "W" WITH PICTURE SYMBOL "W".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-BAD PIC $$W9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "UNREACHABLE".
           STOP RUN.
      *>--- test
      *> id: l1_picture_currency_equivalent_2002
      *> rules: [SR-13.18.40.3-28]
      *> accept: [2002]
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
      *> THE COBOL-2002 LEG of tests/conformance/2023/
      *> l1_picture_currency_equivalent.cob, which carries the full
      *> derivation. The row spans 85/2002/2014/2023 and the rule text
      *> is unchanged across them, but the DISTINGUISHABLE case needs a
      *> currency symbol that is a letter, and CURRENCY SIGN ... WITH
      *> PICTURE SYMBOL enters at COBOL-2002; at COBOL-85 the only
      *> currency symbol is '$', whose occurrences are always the same
      *> character. This fixture pins the earliest edition where the
      *> rule has content, so the equivalence cannot silently become a
      *> 2023-only behaviour.
      *>
      *> DERIVATION IN BRIEF. §2023:13.18.40.3 SR3 -> §2023:12.3.7.3 SR20 ->
      *> §2023:8.1.3.2 GR3 make 'w' and 'W' equivalent basic letters, so the
      *> three occurrences form ONE floating insertion string
      *> (§2023:13.18.40.5 GR6). Its second symbol is the leftmost limit
      *> of the numeric data, so the digit positions are 2, 3 and the
      *> '9' at 4; 12 aligns as 012; rule 6a puts one occurrence of the
      *> currency string immediately preceding the first nonzero
      *> numeric character (position 3) and spaces before it. The
      *> inserted characters are literal-7 = "W" (§2023:12.3.7.3 SR23).
      *> Hence [ W12], identically for the all-uppercase control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PCEQ2.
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
       END PROGRAM L1PCEQ2.
      *>--- test
      *> id: l1c06_currency_non_cobol_equivalence_85
      *> rules: [SR-13.18.40.3-3]
      *> accept: [85]
      *>---
      *> A currency symbol that is not a COBOL character, at COBOL-85,
      *> written in the PICTURE exactly as the CURRENCY SIGN clause
      *> gives it. 1985 VI.4.5.4 GR11: literal-6 "is used in the
      *> PICTURE clause to represent the currency symbol", and it
      *> "may be any character from the computer's character set
      *> except one of the following" (the list does not hold 'é').
      *> cite.py --check "§1985:VI.4.5.4 GR11" -> OK.
      *> 1985 gives no equivalence between such a symbol and any other
      *> character: "All other lowercase letters are not equivalent
      *> to their corresponding uppercase representations"
      *> (1985 VI.5.9.3 SR3), so this test writes only the symbol as
      *> given. The equivalence latitude of 'é' with 'É' is 2014 text
      *> (2014 12.3.6.2 SR20; DOC-A.1-43, band 2014; kb/Work PB6130),
      *> and its witness is l1c06_currency_non_cobol_symbols.
      *> Derivation: PIC é9.99 holding 1.5 edits as 1.50 with the
      *> currency string "é" inserted before it: é1.50.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C06D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "é".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LO PIC é9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1.5 TO WS-LO.
           DISPLAY "LO=[" WS-LO "]".
           EXIT PROGRAM.
       END PROGRAM L1C06D.
      *>--- test
      *> id: pb5174-lowercase-currency-letter-85
      *> rules: [SR-13.18.40.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5174 - 1985:VI.5.9.3 SR3: "The lowercase letters corresponding to the uppercase letters representing
      *> the PICTURE symbols A, B, P, S, V, X, Z, CR, and DB are equivalent to their uppercase representations in a
      *> PICTURE character-string. All other lowercase letters are not equivalent to their corresponding uppercase
      *> representations." (cite.py: OK). The currency symbol is the uppercase W, so w is no PICTURE symbol at
      *> COBOL-85: refused COBOL0808 (1985:VI.5.9.3 SR2 admits only the symbols).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5174LC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "W".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-U PIC W99.
       01  WS-L PIC w99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NOT REACHED".
           STOP RUN.
      *>--- test
      *> id: l1_picture_abbreviation
      *> rules: [SR-13.18.40.3-5]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.40.3 SR5 PICTURE clause — "PIC is an abbreviation
      *> for PICTURE."
      *>   python scripts/spec/cite.py --check 13.18.40.3 "PIC is an
      *>   abbreviation for PICTURE."
      *>   -> OK  §2023:13.18.40.3   (Syntax rules)  [5.]
      *>
      *> DERIVATION. An abbreviation is the SAME word, so the clause is
      *> the same clause however it is spelled and the two spellings
      *> shall be interchangeable in every position the §2023:13.18.40.2
      *> general format allows — including before the optional word IS.
      *> Four entries are written: PIC and PICTURE over one
      *> character-string, then PIC IS and PICTURE IS over another. If
      *> the two spellings are one clause, the pairs are identical data
      *> items, and identity is observable three ways, all displayed:
      *>   size — FUNCTION LENGTH of WS-A and of WS-B is 4 for both,
      *>          because §2023:13.18.40.4 GR4 sizes an item by the number
      *>          of symbols in character-string-1 and both entries
      *>          carry the same character-string;
      *>   category and alignment — WS-A and WS-B are alphanumeric, so
      *>          §2023:14.6.8.5 aligns "AB" at the leftmost character
      *>          position with space fill to the right: [AB  ];
      *>   editing — WS-C and WS-D are numeric-edited, so §2023:14.6.8.2
      *>          rule 5 hands the transfer to §2023:13.18.40's editing
      *>          rules. ZZ9.99 has three integer digit positions and
      *>          two fractional ones; 12.34 aligns on the decimal
      *>          point as 012.34; editing rule 7a replaces the leading
      *>          zero of the Z string with a space and stops at the
      *>          first nonzero numeric character, giving [ 12.34].
      *> A compiler that knew only PICTURE would fail to compile the
      *> WS-A / WS-C entries; one that knew only PIC would fail on
      *> WS-B / WS-D; one that accepted the abbreviation but bound it
      *> to a different clause would print a different length or a
      *> different edited image on one side of a pair.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PICAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(4).
       01 WS-B PICTURE X(4).
       01 WS-C PIC IS ZZ9.99.
       01 WS-D PICTURE IS ZZ9.99.
       01 WS-L PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AB" TO WS-A.
           MOVE "AB" TO WS-B.
           MOVE 12.34 TO WS-C.
           MOVE 12.34 TO WS-D.
           DISPLAY "A=[" WS-A "]".
           DISPLAY "B=[" WS-B "]".
           DISPLAY "C=[" WS-C "]".
           DISPLAY "D=[" WS-D "]".
           MOVE FUNCTION LENGTH(WS-A) TO WS-L.
           DISPLAY "LA=" WS-L.
           MOVE FUNCTION LENGTH(WS-B) TO WS-L.
           DISPLAY "LB=" WS-L.
           GOBACK.
       END PROGRAM L1PICAB.
      *>--- test
      *> id: pb5118-repeat-after-any-symbol
      *> rules: [SR-13.18.40.3-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5118 - 13.18.40.3 SR6: "An unsigned nonzero integer that is enclosed in parentheses indicates the
      *> number of consecutive occurrences of the symbol that immediately precedes the left parenthesis." (cite.py: OK;
      *> 2002 13.16.38.2 SR7 says the same.) Any symbol takes the factor from COBOL-2002: V(1) is one V and CR(1) one CR.
      *> A-ITEM is 999V9: 123.4 moves to 999.9 as 123.4; C-ITEM is 99CR, -5 edits as 05CR.
      *> conformance:pb5118-repeat-after-v-85 is the refused side at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5118RA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-ITEM PIC 9(3)V(1)9 VALUE 123.4.
       01  C-ITEM PIC 9(2)CR(1).
       01  A-EDIT PIC 999.9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE A-ITEM TO A-EDIT.
           DISPLAY A-EDIT.
           MOVE -5 TO C-ITEM.
           DISPLAY C-ITEM.
           GOBACK.
       END PROGRAM PB5118RA.
