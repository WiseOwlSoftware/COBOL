*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb64t6_locale_size_ec
*> rules: [GR-13.18.40.5-14]
*> accept: [2002]
*> portable: unverified
*>---
      *> PB64 T6 — EC-LOCALE-SIZE, the condition's FIRST raise site (ISO 13.18.40.5 r14 b: "If any truncated
      *> character is neither a zero nor a space caused by a suppressed zero, the EC-LOCALE-SIZE exception
      *> condition is set to exist"; Table 13 FATAL; DESIGN-locale-facility risk R5 - a registered EC needs a
      *> golden that FIRES it). BOTH silent arms are pinned too, or the raise site is unfalsified:
      *>   SILENT #1 - SIZE 8 truncates exactly the four suppressed-zero spaces (the r14 b exemption).
      *>   RAISE  #1 - SIZE 7 also truncates the '1', a nonzero digit: the declarative observes the condition and
      *>               the MOVE is interrupted, so S7 keeps its initial spaces.
      *>   SILENT #2 - SIZE 11 truncates only the literal zero digit '0'.
      *>   RAISE  #2 - SIZE 10 also truncates the grouping separator ',' - r14 b is CHARACTER-based, not Table
      *>               13's narrower "digits were truncated" gloss; C10 keeps its initial spaces.
       >>TURN EC-LOCALE-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T6SZ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S8 PIC ZZZZZZ9.99 LOCALE IS US SIZE IS 8.
       01 S7 PIC ZZZZZZ9.99 LOCALE IS US SIZE IS 7.
       01 C11 PIC 9999999.99 LOCALE IS US SIZE IS 11.
       01 C10 PIC 9999999.99 LOCALE IS US SIZE IS 10.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-SIZE.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE 1234.50 TO S8
           DISPLAY "SILENT1=[" S8 "]"
           MOVE 1234.50 TO S7
           DISPLAY "AFTER1=[" S7 "]"
           MOVE 1234.50 TO C11
           DISPLAY "SILENT2=[" C11 "]"
           MOVE 1234.50 TO C10
           DISPLAY "AFTER2=[" C10 "]"
           GOBACK.
END PROGRAM PB64T6SZ.
*>--- test
*> id: pb4514-deedit-embedded-char1-at-85
*> rules: [GR-13.18.40.5-6]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.40.2 Format 1 - the PICTURE EDITING phrase is a COBOL-2023 introduction
*> (Annex E.3.3 item 19), so below 2023 the version-conformance pass rejects it (COBOL0900). The
*> companion POSITIVE golden is pb4514_deedit_embedded_char1_sign, in this directory.
identification division.
program-id. PB4514NEG.
data division.
working-storage section.
01 em-t   pic --T--9 editing T is ":".
01 n      pic s9(5) sign leading separate.
procedure division.
    move -555 to em-t
    move em-t to n
    display n
    stop run.
*>--- test
*> id: pb4621-deedit-char1-outside-floating-at-85
*> rules: [GR-13.18.40.5-6]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.40.2 Format 1 - the PICTURE EDITING phrase is a COBOL-2023 introduction
*> (Annex E.3.3 item 19), so below 2023 the version-conformance pass rejects it (COBOL0900). The
*> companion POSITIVE golden is pb4621_deedit_char1_outside_floating_string, in this directory.
identification division.
program-id. PB4621NEG.
data division.
working-storage section.
01 lm-t   pic T--9 editing T is "-".
01 n      pic s9(5) sign leading separate.
procedure division.
    move 55 to lm-t
    move lm-t to n
    display n
    stop run.
*>--- test
*> id: pb4703-deedit-for-floating-embedded-at-85
*> rules: [GR-13.18.40.5-6]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.40.2 Format 1 - the PICTURE EDITING phrase is a COBOL-2023 introduction
*> (Annex E.3.3 item 19), so below 2023 the version-conformance pass rejects it (COBOL0900). The
*> companion POSITIVE golden is pb4703_deedit_for_floating_embedded_landing, in this directory.
identification division.
program-id. PB4703NEG.
data division.
working-storage section.
01 fa   pic LLTLL9 editing L for negative is "-" positive is "+" editing T is ":".
01 n    pic s9(5) sign leading separate.
procedure division.
    move -555 to fa
    move fa to n
    display n
    stop run.
*>--- test
*> id: pb4755-deedit-for-floating-blank-landing-before-z-at-85
*> rules: [GR-13.18.40.5-6]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.40.2 Format 1 - the PICTURE EDITING phrase is a COBOL-2023 introduction
*> (Annex E.3.3 item 19), so below 2023 the version-conformance pass rejects it (COBOL0900). The
*> companion POSITIVE golden is pb4755_deedit_for_floating_blank_landing_before_z, in this directory.
identification division.
program-id. PB4755NEG.
data division.
working-storage section.
01 fw   pic LLLZZ9 editing L for negative is "((".
01 n    pic s9(5) sign leading separate.
procedure division.
    move 5 to fw
    move fw to n
    display n
    stop run.
*>--- test
*> id: pb4703_deedit_for_floating_embedded_landing
*> rules: [GR-13.18.40.5-6, GR-13.18.40.4-14, GR-14.9.25.4-6]
*> accept: [2023]
*> portable: unverified
*>---
*> kb/Work PB4703 - a floating string lands its sign (or currency string) on a simple insertion symbol
*> EMBEDDED in it, and de-editing reads the landed text back.
*> ISO/IEC 1989:2023 13.18.40.5 rule 6: "The currency symbol, the extended editing sign control symbols,
*> if specified, and the fixed editing sign control symbols '+' and '-' are used as the floating insertion
*> symbols" and "Any of the simple insertion editing symbols embedded in this string or to the immediate
*> right of this string are part of the string"; rule 6 a) lands the replacement character(s) in the
*> position(s) immediately preceding the first nonzero numeric character, "Any character positions
*> preceding this (these) insertion character(s) will contain the space character". Table 9 gives the
*> extended editing sign control symbol literal-2 for a negative value and literal-3 otherwise (13.18.40.3
*> SR12c: the unspecified side is spaces). 14.9.25.4 general rule 6 d) 1: de-editing "establishes the
*> operand's numeric value, which may be signed".
*>   PIC LLTLL9 EDITING L FOR NEGATIVE "-" POSITIVE "+" EDITING T IS ":" - the floating string is L L T L L,
*>   the 9 is the last digit position; its digit positions (the string's second and later L, and the 9)
*>   hold 0555 for a magnitude of 555.
*>   A  -555  -> positions L1 (zero, suppressed) and T are suppressed; the sign lands at the rightmost,
*>               T: "  -555", de-edited -555 -> "-00555".
*>   B   555  -> "  +555" -> "+00555".
*>   C -1555  -> the 1 at L1 is nonzero, T keeps ':', the sign lands at the first position: "-1:555".
*>   D  literal of T is itself "-": -555 -> "  -555" (sign at T, nothing before it) -> "-00555";
*>      1555 -> "+1-555" (the digit 1 precedes T, so its "-" is the literal) -> "+01555".
*>   E  literal-2 and literal-3 two characters wide ("((" and "))"): the landed text is written whole
*>      (GR14 'es': one occurrence of the literal counts in the size): -555 -> "  ((555", 555 -> "  ))555".
*>   W  literal-2 "((" with literal-3 left to its default (SR12c: two spaces): the positive landing is two
*>      spaces wide (GR14 'es'). PIC LLTLL9 EDITING L FOR NEGATIVE IS "((" EDITING T IS ":" holds 555 as
*>      "    555": the sign lands at T, the rightmost suppressed position (one space for each of the two
*>      positions before it, two for the landing), and de-edits to "+00555"; -555 is "  ((555" -> "-00555".
*>   PIC $$B$$9 and PIC $$,$$9 with CURRENCY SIGN IS "USD" - the currency STRING lands on the embedded
*>   B or ',' (GR14 'cs': the first occurrence adds the string's length): 555 -> "  USD555",
*>   1555 -> "USD1 555" and "USD1,555".
*>   PIC LLL9 EDITING L FOR POSITIVE "+" - the negative text is the space (SR12c): 5 -> "  +5", -5 -> "   5".
*>   De-editing reads the sign from the landed "+" and not from the spaces of the suppressed positions.
*>   PIC --.T9 EDITING T IS "-": the floating string ends at the decimal point, so the "-" literal of T
*>   after it is not the sign: 0.5 -> "  .-5" (positive), -0.5 -> " -.-5" (the sign lands before the point).
*>   PIC LLL9 EDITING L FOR NEGATIVE IS " -" - a literal that BEGINS with a space (SR9 and SR12 limit only a
*>   literal's kind and width): the landed text is the two characters " -" at the third L, so -5 -> "   -5";
*>   5 -> the positive text is two spaces (SR12c): "    5". The same literal on PIC LLTLL9 EDITING T IS ":" lands
*>   on T: -555 -> "   -555", 555 -> "    555", -1555 -> " -1:555".
*>   PIC --T--9 and PIC ++T++9 with EDITING T IS "::" (an embedded symbol two characters wide, GR14 'es'): rule 6 a)
*>   places a SINGLE occurrence of the sign into the position preceding the first nonzero digit, here the slot of T,
*>   whose other character holds the replacement space (docs/CONFORMANCE.md, the embedded-landing determination):
*>   -555 -> "   -555" in both, 555 -> "    555" (minus string, positive: a space) and "   +555" (plus string).
identification division.
program-id. PB4703EMB.
environment division.
configuration section.
special-names.
    currency sign is "USD" with picture symbol "$".
data division.
working-storage section.
01 fa   pic LLTLL9 editing L for negative is "-" positive is "+" editing T is ":".
01 fb   pic LLTLL9 editing L for negative is "-" positive is "+" editing T is "-".
01 fe   pic LLTLL9 editing L for negative is "((" positive is "))" editing T is ":".
01 fw   pic LLTLL9 editing L for negative is "((" editing T is ":".
01 ca   pic $$B$$9.
01 cb   pic $$,$$9.
01 hp   pic LLL9 editing L for positive is "+".
01 ip   pic --.T9 editing T is "-".
01 ja   pic LLL9 editing L for negative is " -".
01 jb   pic LLTLL9 editing L for negative is " -" editing T is ":".
01 km   pic --T--9 editing T is "::".
01 kp   pic ++T++9 editing T is "::".
01 src  pic s9v9.
01 n    pic s9(5) sign leading separate.
01 m    pic s9v9 sign leading separate.
procedure division.
    move -555 to fa
    move fa to n
    display "A[" fa "] " n
    move 555 to fa
    move fa to n
    display "B[" fa "] " n
    move -1555 to fa
    move fa to n
    display "C[" fa "] " n
    move -555 to fb
    move fb to n
    display "D1[" fb "] " n
    move 1555 to fb
    move fb to n
    display "D2[" fb "] " n
    move -555 to fe
    move fe to n
    display "E1[" fe "] " n
    move 555 to fe
    move fe to n
    display "E2[" fe "] " n
    move 555 to fw
    move fw to n
    display "W1[" fw "] " n
    move -555 to fw
    move fw to n
    display "W2[" fw "] " n
    move 555 to ca
    move ca to n
    display "F1[" ca "] " n
    move 1555 to ca
    move ca to n
    display "F2[" ca "] " n
    move 1555 to cb
    move cb to n
    display "F3[" cb "] " n
    move 5 to hp
    move hp to n
    display "G1[" hp "] " n
    move -5 to hp
    move hp to n
    display "G2[" hp "] " n
    move 0.5 to src
    move src to ip
    move ip to m
    display "H1[" ip "] " m
    move -0.5 to src
    move src to ip
    move ip to m
    display "H2[" ip "] " m
    move -5 to ja
    move ja to n
    display "J1[" ja "] " n
    move 5 to ja
    move ja to n
    display "J2[" ja "] " n
    move -555 to jb
    move jb to n
    display "J3[" jb "] " n
    move 555 to jb
    move jb to n
    display "J4[" jb "] " n
    move -1555 to jb
    move jb to n
    display "J5[" jb "] " n
    move -555 to km
    move km to n
    display "K1[" km "] " n
    move 555 to km
    move km to n
    display "K2[" km "] " n
    move 555 to kp
    move kp to n
    display "K3[" kp "] " n
    move -555 to kp
    move kp to n
    display "K4[" kp "] " n
    GOBACK.
END PROGRAM PB4703EMB.
*>--- test
*> id: pb490_simple_insertion_strings_2002
*> rules: [GR-13.18.40.5-6, GR-13.18.40.5-7]
*> accept: [2002]
*> portable: unverified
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
       PROGRAM-ID. PB490S2.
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
           GOBACK.
END PROGRAM PB490S2.
*>--- test
*> id: pb490_simple_insertion_strings_2014
*> rules: [GR-13.18.40.5-6, GR-13.18.40.5-7]
*> accept: [2014]
*> portable: unverified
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
       PROGRAM-ID. PB490S3.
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
           GOBACK.
END PROGRAM PB490S3.
*>--- test
*> id: pb490_simple_insertion_strings_2023
*> rules: [GR-13.18.40.5-6, GR-13.18.40.5-7]
*> accept: [2023]
*> portable: unverified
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
       PROGRAM-ID. PB490S4.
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
           GOBACK.
END PROGRAM PB490S4.
*>--- test
*> id: pb2639_floating_char1_digit_positions
*> rules: [GR-13.18.40.5-6, GR-14.7.5-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB2639 - a FLOATING extended editing sign control symbol
      *>   (a PICTURE EDITING character-1 repeated, 13.18.40.5 rule 6) is
      *>   a DIGIT POSITION in every consumer of the mask: the render, the
      *>   ON SIZE ERROR capacity, the fraction scale and the de-editing
      *>   MOVE. Rule 6 first sentence: "The currency symbol, the extended
      *>   editing sign control symbols, if specified, and the fixed
      *>   editing sign control symbols '+' and '-' are used as the
      *>   floating insertion symbols"; fourth paragraph: "The second
      *>   floating symbol represents the leftmost limit of the numeric
      *>   data that may be stored in the item", so the first L is the
      *>   symbol itself and each later L is a digit position - to the
      *>   right of the decimal point too (rule 6 way b: all numeric
      *>   positions written with the same symbol; SR29 only requires one
      *>   insertion symbol to the LEFT of the point).
      *>   14.7.5 rule 3: a size error only when the result, "after radix
      *>   point alignment", is "further from zero than permitted".
      *>
      *>   C  LLLL9.99 EDITING L FOR NEGATIVE "DEBIT ": 3 floating digit
      *>      positions + the 9 = 4 integer digits, 2 fraction digits.
      *>      The size is 13 (Annex D.24: 6 for the first L, 3 for the
      *>      next three, 4 for the numbers). Positive side defaults to
      *>      six spaces (SR12 c).
      *>        10      -> "0010.00", L3 is the last zero: the literal
      *>                   lands there -> 1 space + 1 space + "DEBIT "
      *>                   (negative) + "10.00"
      *>        9999.99 -> fills all four integer positions, the literal
      *>                   lands on the first L (6 characters)
      *>        10000   -> five integer digits: SIZE ERROR, unchanged
      *>   G  LLL.LL EDITING L FOR NEGATIVE "-" (6 characters): integer
      *>      digits L2 and L3, fraction digits L4 and L5, positive side
      *>      one space (SR12 c). 1.5 -> "01.50": the sign lands on L2.
      *>      0.25 -> "00.25": the sign lands immediately before the
      *>      decimal point (rule 6 way a). 100 has three integer digits:
      *>      SIZE ERROR; MOVE truncates the high-order end (14.6.8.2).
      *>   De-editing MOVE (14.9.25.4 rule 5) reads the image back at the
      *>   mask scale 2: " -1.50" into 9V99 is 1.50 (absolute value,
      *>   rule 6 b), into S9V99 is -1.50.
      *>   cite.py --check 13.18.40.5 "The second floating symbol
      *>   represents the leftmost limit of the numeric data that may be
      *>   stored in the item" -> OK 13.18.40.5 6)
      *>   cite.py --check 14.7.5 "further from zero than permitted for
      *>   the associated resultant data item" -> OK 14.7.5 3)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2639FD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C-ITEM PIC IS LLLL9.99 EDITING L FOR NEGATIVE IS "DEBIT ".
       01 G-ITEM PIC IS LLL.LL EDITING L FOR NEGATIVE IS "-".
       01 N      PIC 9V99.
       01 SN     PIC S9V99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 1 TO C-ITEM.
           COMPUTE C-ITEM = -10
               ON SIZE ERROR DISPLAY "C1 size error"
               NOT ON SIZE ERROR DISPLAY "C1 [" C-ITEM "]"
           END-COMPUTE.
           COMPUTE C-ITEM = 9999.99
               ON SIZE ERROR DISPLAY "C2 size error"
               NOT ON SIZE ERROR DISPLAY "C2 [" C-ITEM "]"
           END-COMPUTE.
           COMPUTE C-ITEM = -9999.99
               ON SIZE ERROR DISPLAY "C3 size error"
               NOT ON SIZE ERROR DISPLAY "C3 [" C-ITEM "]"
           END-COMPUTE.
           COMPUTE C-ITEM = 10000
               ON SIZE ERROR DISPLAY "C4 size error"
               NOT ON SIZE ERROR DISPLAY "C4 [" C-ITEM "]"
           END-COMPUTE.
           DISPLAY "C4 kept [" C-ITEM "]".
           COMPUTE C-ITEM = -123.45
               ON SIZE ERROR DISPLAY "C5 size error"
               NOT ON SIZE ERROR DISPLAY "C5 [" C-ITEM "]"
           END-COMPUTE.
           MOVE 1.5 TO G-ITEM.
           DISPLAY "G1 [" G-ITEM "]".
           MOVE -1.5 TO G-ITEM.
           DISPLAY "G2 [" G-ITEM "]".
           MOVE G-ITEM TO N.
           DISPLAY "G2 -> 9V99 " N.
           MOVE G-ITEM TO SN.
           IF SN = -1.5 DISPLAY "G2 -> S9V99 is -1.50"
           ELSE DISPLAY "G2 -> S9V99 is wrong".
           MOVE 0.25 TO G-ITEM.
           DISPLAY "G3 [" G-ITEM "]".
           MOVE -0.25 TO G-ITEM.
           DISPLAY "G4 [" G-ITEM "]".
           MOVE 100.5 TO G-ITEM.
           DISPLAY "G5 [" G-ITEM "]".
           COMPUTE G-ITEM = 99.99
               ON SIZE ERROR DISPLAY "G6 size error"
               NOT ON SIZE ERROR DISPLAY "G6 [" G-ITEM "]"
           END-COMPUTE.
           COMPUTE G-ITEM = 100
               ON SIZE ERROR DISPLAY "G7 size error"
               NOT ON SIZE ERROR DISPLAY "G7 [" G-ITEM "]"
           END-COMPUTE.
           DISPLAY "G7 kept [" G-ITEM "]".
           GOBACK.
END PROGRAM PB2639FD.
*>--- test
*> id: pb4514_deedit_embedded_char1_sign
*> rules: [GR-13.18.40.5-6, GR-14.9.25.4-6]
*> accept: [2023]
*> portable: unverified
*>---
*> kb/Work PB4514 (review round 1, R1-1) - de-editing recovers the sign a floating '+' or '-' string
*> landed on a PICTURE EDITING character-1 embedded in the string.
*> ISO/IEC 1989:2023 13.18.40.5 rule 6: "Any of the simple insertion editing symbols embedded in this
*> string or to the immediate right of this string are part of the string", and rule 3 makes an IS-form
*> character-1 a simple insertion symbol, so PIC --T--9 EDITING T IS ":" is one floating string whose
*> third position is a landing position; rule 6 a) lands the sign at the rightmost suppressed position
*> of the string. 14.9.25.4 general rule 6 d) 1: de-editing "establishes the operand's numeric value,
*> which may be signed", the sign being the one editing put there (Table 9).
*>   A  -555 -> PIC --T--9: digits 0555 fill the last three positions of the string, the position of T
*>      is the rightmost suppressed one, the sign lands there: "  -555"; de-edited -555 -> "-00555".
*>   B  555 -> "   555" (the floating '-' is a space for a positive value); -> "+00555".
*>   C  -555 -> PIC ++T++9: "  -555" (Table 9, '-' for a negative value); -> "-00555".
*>   D  555 -> PIC ++T++9: "  +555"; -> "+00555".
*>   E  -1555 -> PIC --T--9: digits 1555, the T position holds the ':' (a nonzero digit precedes it), the
*>      sign lands at the leftmost position: "-1:555"; -> "-01555".
*>   When the character-1 literal IS "-" (PIC --T--9 EDITING T IS "-") the landed sign and the literal are
*>   the same character, told apart by position: rule 6 a) places the sign immediately preceding
*>   "the first nonzero numeric character in the item" and spaces before it, so the string positions
*>   before the first nonzero digit hold only spaces or the sign; a '-' at T with no digit of the string
*>   before it is the landed sign, and one after a digit is the literal.
*>   F  -555 -> "  -555" -> "-00555" (the sign landed at T, no digit before it)
*>   G  1555 -> " 1-555" -> "+01555" (the digit 1 precedes T, so the '-' is the literal)
*>   H  -555 -> PIC ++T++9: "  -555" -> "-00555"
*>   I  -1555 -> "-1-555" -> "-01555" (the literal after the digit 1, the sign at the leftmost position)
identification division.
program-id. PB4514EMB.
data division.
working-storage section.
01 em-t   pic --T--9 editing T is ":".
01 ep-t   pic ++T++9 editing T is ":".
01 em-d   pic --T--9 editing T is "-".
01 ep-d   pic ++T++9 editing T is "-".
01 n      pic s9(5) sign leading separate.
procedure division.
    move -555 to em-t
    move em-t to n
    display "A[" em-t "] " n
    move 555 to em-t
    move em-t to n
    display "B[" em-t "] " n
    move -555 to ep-t
    move ep-t to n
    display "C[" ep-t "] " n
    move 555 to ep-t
    move ep-t to n
    display "D[" ep-t "] " n
    move -1555 to em-t
    move em-t to n
    display "E[" em-t "] " n
    move -555 to em-d
    move em-d to n
    display "F[" em-d "] " n
    move 1555 to em-d
    move em-d to n
    display "G[" em-d "] " n
    move -555 to ep-d
    move ep-d to n
    display "H[" ep-d "] " n
    move -1555 to em-d
    move em-d to n
    display "I[" em-d "] " n
    GOBACK.
END PROGRAM PB4514EMB.
*>--- test
*> id: pb4621_deedit_char1_outside_floating_string
*> rules: [GR-13.18.40.5-6, GR-14.9.25.4-6]
*> accept: [2023]
*> portable: unverified
*>---
*> kb/Work PB4621 - de-editing reads the landed sign only at a PICTURE EDITING character-1 that is PART of
*> the floating '+' or '-' string, never at one outside it.
*> ISO/IEC 1989:2023 13.18.40.5 rule 3: "Simple insertion editing results in the insertion character
*> occupying the same character position in the edited item as the associated symbol occupies in
*> character-string-1", so a character-1 renders its literal. Rule 6: "Any of the simple insertion editing
*> symbols embedded in this string or to the immediate right of this string are part of the string", so a
*> character-1 LEFT of the first floating symbol, or past the string's end, is no landing position of the
*> sign: its position always holds the literal. 14.9.25.4 general rule 6 d) 1: de-editing "establishes the
*> operand's numeric value, which may be signed", the sign being the one editing put there (Table 9).
*>   A  55 -> PIC T--9, T is "-": T shows "-", the leftmost '-' is the symbol itself and a space for a
*>      positive value, then the digits: "- 55" -> +00055 (the literal is not the sign)
*>   B  -55 -> "--55" (the literal, then the sign at the leftmost string position) -> -00055
*>   C  55 -> PIC T++9, T is "-": "-+55" (a positive value lands '+') -> +00055
*>   D  -55 -> "--55" -> -00055
*>   E  55 -> PIC --9T9, T is "-" and a 9 stands between the string and T: "  5-5" -> +00055
*>   F  -55 -> " -5-5" (the sign lands at the rightmost suppressed position, the literal follows the
*>      digit 5) -> -00055
identification division.
program-id. PB4621OUT.
data division.
working-storage section.
01 lm-t   pic T--9 editing T is "-".
01 lp-t   pic T++9 editing T is "-".
01 rm-t   pic --9T9 editing T is "-".
01 n      pic s9(5) sign leading separate.
procedure division.
    move 55 to lm-t
    move lm-t to n
    display "A[" lm-t "] " n
    move -55 to lm-t
    move lm-t to n
    display "B[" lm-t "] " n
    move 55 to lp-t
    move lp-t to n
    display "C[" lp-t "] " n
    move -55 to lp-t
    move lp-t to n
    display "D[" lp-t "] " n
    move 55 to rm-t
    move rm-t to n
    display "E[" rm-t "] " n
    move -55 to rm-t
    move rm-t to n
    display "F[" rm-t "] " n
    GOBACK.
END PROGRAM PB4621OUT.
