*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb64t1-alphabet-locale-name-undeclared
*> rules: [SR-12.3.7.3-24]
*> portable: unverified
*>---
      *> ISO 12.3.7.3 SR24: "locale-name-2 shall be a locale-name defined by the LOCALE clause" - the ALPHABET clause's
      *> named IS LOCALE form referencing a name no LOCALE clause declares: the same COBOL1664 every reference site
      *> draws, citing its own rule (kb/Work PB64 T1). The program otherwise binds (the alphabet falls back to the
      *> current-locale form) so the diagnostic is the only thing between this source and a compiled program.
      *> The ALPHABET clause is written FIRST, in the 12.3.7.2 format order, and the LOCALE clause after it declares
      *> only ES. Locale-names resolve after the whole paragraph is bound (kb/Work PB1558), so the .err pins
      *> "declared: ES": the refusal is SR24's, not an artifact of which clause came first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T1AUND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET SWE IS LOCALE SV
           LOCALE ES IS "es-ES".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb5614-implied-dollar-national-refused-from-2014
*> rules: [SR-12.3.7.3-25, SR-12.3.7.3-28]
*>---
      *> kb/Work PB5614 - from COBOL-2014 §2014:12.3.6.2 SR25 says "If a source unit does not contain a CURRENCY SIGN
      *> clause that specifies '$' as the currency symbol (either as literal-7 or literal-8), the clause CURRENCY SIGN
      *> '$' PICTURE SYMBOL '$' is implied for that source unit", and its SR28 (the same rule as §2023:12.3.7.3 SR28 of
      *> the SPECIAL-NAMES paragraph's CURRENCY SIGN clause) confines a symbol whose literal-7 is alphanumeric to a numeric-edited item with usage display. The implied
      *> clause's literal-7 is the alphanumeric '$', so the national item NC5 is refused at 2014 and 2023. At
      *> COBOL-2002 there is no implied clause and the same item is accepted
      *> (g2002-default-currency-sign-national-edited).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5614IN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NC5 PIC $9.99 USAGE NATIONAL.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED"
           STOP RUN.
*>--- test
*> id: pb791-currency-figurative-literal-8
*> rules: [SR-12.3.7.3-26]
*> portable: unverified
*>---
      *> kb/Work PB791 - ISO 12.3.7.3 SR26: "Literal-8 shall be an alphanumeric or national literal consisting of a
      *> single character ... It shall be neither a figurative constant nor a hexadecimal literal" (cite.py --check
      *> 12.3.7.3 "It shall be neither a figurative constant nor a hexadecimal literal"). QUOTE is a figurative
      *> constant (one character, the quotation mark - which SR27 would forbid as a symbol anyway); the screen answers
      *> SR26 first because it asks what the operand IS as written, not what it decodes to.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB791C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN "USD" PICTURE SYMBOL QUOTE.
       DATA DIVISION.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb791-currency-hexadecimal-literal-8
*> rules: [SR-12.3.7.3-26]
*> portable: unverified
*>---
      *> kb/Work PB791 - ISO 12.3.7.3 SR26 (cite.py --check 12.3.7.3 "It shall be neither a figurative constant nor a
      *> hexadecimal literal"): literal-8 shall not be a hexadecimal literal, WHATEVER IT DECODES TO. X"24" decodes
      *> to '$', which is outside SR27's forbidden set, so the clause used to bind with no diagnostic at all (only a
      *> hexadecimal literal-8 spelling a forbidden character, such as X"41", was refused - by SR27, for a reason SR26
      *> makes irrelevant).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB791D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN "USD" PICTURE SYMBOL X"24".
       DATA DIVISION.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1089-currency-symbol-literal7-class-usage
*> rules: [SR-12.3.7.3-28]
*> portable: unverified
*>---
      *> kb/Work PB1089 - 12.3.7.3 SR28: "If literal-7 is of class alphanumeric, the associated currency symbol may
      *> be used only to define a numeric-edited item with usage display. If literal-7 is of class national, the
      *> associated currency symbol may be used only to define a numeric-edited item with usage national." The
      *> currency set recorded symbol -> string and DISCARDED literal-7's class at the CURRENCY SIGN clause, so no
      *> PICTURE could be asked; each of these compiled and ran. The class is now half of the set's definition
      *> (CurrencyDefinition) and the one USAGE x PICTURE screen asks it, for a written USAGE and for one acquired
      *> from the group (13.18.60.4 GR1) alike: COBOL2883.
      *>
      *> NC1  a NATIONAL literal-7 ('#' = N"EUR") on a DISPLAY item.
      *> NC2  an ALPHANUMERIC literal-7 ('U' = "USD") on a NATIONAL item.
      *> NC3  the same alphanumeric symbol on an item whose NATIONAL usage comes from its group.
      *> NC4  a bare NATIONAL literal-7 (N"@" - one character is both string and symbol, SR22) on a DISPLAY item.
      *> NC5  the implied '$': SR25 implies CURRENCY SIGN '$' PICTURE SYMBOL '$', whose literal-7 is the ALPHANUMERIC
      *>      literal '$', so SR28's first sentence confines '$' to usage display. (The standard's text is the only
      *>      authority here: the implied clause's literal-7 is written alphanumeric and SR28 says "may be used only".)
      *>      From COBOL-2014 only (§2014:12.3.6.2 SR25): COBOL-2002 implies no clause, so there NC5 compiles
      *>      (g2002-default-currency-sign-national-edited) and the case is refused at 2002 through NC2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1089NC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS N"EUR" WITH PICTURE SYMBOL "#"
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "U"
           CURRENCY SIGN IS N"@".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NC1 PIC #9.99.
       01 NC2 PIC U9.99 USAGE NATIONAL.
       01 NC3G USAGE NATIONAL.
          05 NC3 PIC U9.99.
       01 NC4 PIC @9.99.
       01 NC5 PIC $9.99 USAGE NATIONAL.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1089_currency_literal7_class_pairings
*> rules: [SR-12.3.7.3-28]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1089 - 12.3.7.3 SR28's CONFORMING pairings. "If literal-7 is of class alphanumeric, the associated
      *> currency symbol may be used only to define a numeric-edited item with usage display. If literal-7 is of
      *> class national, the associated currency symbol may be used only to define a numeric-edited item with
      *> usage national." Each symbol below is used only the way its literal-7's class allows:
      *>   '#' = N"EUR"  national      -> EN, a USAGE NATIONAL numeric-edited item
      *>   'U' = "USD"   alphanumeric  -> UD, a USAGE DISPLAY numeric-edited item
      *>   '$'  (SR25's implied CURRENCY SIGN '$' PICTURE SYMBOL '$', an alphanumeric literal-7) -> DD, display
      *> 13.18.40.4 GR14 puts the currency STRING where the symbol stands, so 1.5 in a picture of one fixed
      *> insertion symbol, one integer digit, a point and two decimals reads EUR1.50 / USD1.50 / $1.50. The national
      *> item is displayed through its alphanumeric image, so it prints the same characters.
      *> Introduced in COBOL-2002 (the PICTURE SYMBOL phrase and national literals).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1089POS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS N"EUR" WITH PICTURE SYMBOL "#"
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EN PIC #9.99 USAGE NATIONAL.
       01 UD PIC U9.99.
       01 DD PIC $9.99.
       PROCEDURE DIVISION.
           MOVE 1.5 TO EN UD DD.
           DISPLAY "EN=[" EN "] UD=[" UD "] DD=[" DD "]".
           GOBACK.
END PROGRAM PB1089POS.
*>--- test
*> id: l1-display-upon-input-only-device
*> rules: [SR-12.3.7.3-7, DOC-A.1-59]
*> portable: unverified
*>---
      *> ISO §2023:14.9.11.3 SR2 DISPLAY statement — the UPON mnemonic "shall be associated with an implementor-defined
      *> device-name that is identified in the operating environment as a hardware or software device CAPABLE OF
      *> RECEIVING DATA FROM THE PROGRAM".
      *>   python scripts/spec/cite.py --check 14.9.11.3 "shall be associated with an implementor-defined
      *>   device-name that is identified in the operating environment as a hardware or software device capable
      *>   of receiving data from the program"  ->  OK  §2023:14.9.11.3 SR2
      *>
      *> The COMPLEMENT of Annex A.1 item 59's determination (docs/CONFORMANCE.md#DOC-A.1-59), and the leg that
      *> makes the item-59 golden a MEASUREMENT of a device SET rather than of one name: SYSIN is the implementor
      *> device-name for the ACCEPT side, is NOT capable of receiving data from the program, and a DISPLAY UPON a
      *> mnemonic bound to it violates SR2. An implementation whose UPON phrase accepted every declared mnemonic
      *> would compile this and write program output onto the input stream.
      *> The rule is a SYNTAX rule at every edition — SPECIAL-NAMES device-name mnemonics and the DISPLAY UPON
      *> phrase are both COBOL-85 — so the rejection is required at all four.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DSPN1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYSIN IS L1-IN.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "X" UPON L1-IN
           STOP RUN.
*>--- test
*> id: pb862-unavailable-device-name
*> rules: [SR-12.3.7.3-8, DOC-A.1-189]
*> portable: unverified
*>---
      *> kb/Work PB862 - ISO 12.3.7.3 SR8: "The implementor shall specify the names that are available for
      *> switch-name-1, feature-name-1, and device-name-1."  WiseOwl COBOL specifies them in ONE table
      *> (Binding/ImplementorNames.cs; docs/CONFORMANCE.md section 7, A.1 items 189/190/191) and CONSOEL is not
      *> one of them.  Before the table this entry compiled and registered PRT as the mnemonic of a device
      *> named CONSOEL; the typo surfaced only at the DISPLAY that used it, as a device "not capable of
      *> receiving data" - and a program that declared the entry but never used it compiled clean.  The
      *> refusal is now at the DECLARATION, by name: COBOL2241.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB862DEV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CONSOEL IS PRT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE".
           STOP RUN.
*>--- test
*> id: pb101_standard_compare
*> rules: [SR-12.3.7.3-9, GR-12.3.7.4-17, AR-15.3-12, AR-15.85.3-1, AR-15.85.3-2, AR-15.85.3-3, AR-15.85.3-5, AR-15.85.3-6, RV-15.85.4-1, RV-15.85.4-3, RV-15.85.4-4, RV-15.85.4-5, RV-15.85.4-6, RV-15.85.4-7, FMT-15.85.2, DOC-A.1-42]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 15.85 STANDARD-COMPARE + the SPECIAL-NAMES ORDER TABLE clause (12.3.7.2) — increment T7 of
      *> docs/rearchitecture/DESIGN-locale-facility.md 4.9 (kb/Work PB101; owner decision Q4, 2026-08-18).
      *> WiseOwl COBOL claims Annex A.3 item 25: "Implements collation behavior consistent with ISO/IEC 14651
      *> through derived tables and CLDR/UCA data."
      *>
      *> The general format (15.85.2) is
      *>     FUNCTION STANDARD-COMPARE ( argument-1 argument-2 [ ordering-name-1 ] [ argument-4 ] )
      *> ORDER TABLE is bracketed WITHOUT an ellipsis in 12.3.7.2, so ONE clause per paragraph; OT1 names the
      *> default table 15.85.3 r5 spells 'ISO 14651_2020_TABLE1' (12.3.7.4 NOTE 5 spells the same table
      *> 'ISO_14651_2020_TABLE1'; both resolve).
      *>
      *> What each line proves:
      *>   L1/L2/L3  — 15.85.4 r5's "ordering level being used": level 1 is base letters (case and accents
      *>               invisible), level 2 adds accents, level 3 adds case (CLDR root: lowercase first).
      *>   L3HY/L4HY — the ISO/IEC 14651 default treatment of punctuation: variable characters are ignored
      *>               through level 3 and weighted at level 4, so "a-b" = "ab" at 3 and "a-b" < "ab" at 4.
      *>   OMHY      — 15.85.4 r1: "If argument-4 is unspecified, the highest level defined in the ordering
      *>               table is used" — it must equal the level-4 answer, not the level-3 one.
      *>   RES       — 15.85.4's NOTE: "not necessarily a character-by-character comparison and not
      *>               necessarily a case-sensitive comparison". Ordinally 'R' (x52) < 'r' (x72), so a
      *>               code-unit comparison would answer ">" where the cultural ordering answers "<".
      *>   TRAIL/SPC — 15.85.4 r4: trailing spaces truncated, an all-space operand truncated to ONE space.
      *>   LEN       — 15.85.4 r7: "The length of the returned value is 1."
      *> Non-ASCII appears only inside literals (UTF-8 source); every DISPLAY is ASCII.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB101SCMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE OT1 IS "ISO 14651_2020_TABLE1".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-ACC  PIC X   VALUE "á".
       01 R-ACC  PIC X(6) VALUE "Résumé".
       01 LEN-R  PIC 9.
       PROCEDURE DIVISION.
       MAIN.
      *> Level 1 — base letters only (15.85.4 r5).
           DISPLAY "L1AA=" FUNCTION STANDARD-COMPARE("a" "A" OT1 1).
           DISPLAY "L1AC=" FUNCTION STANDARD-COMPARE("a" A-ACC OT1 1).
      *> Level 2 — accents count, case does not.
           DISPLAY "L2AA=" FUNCTION STANDARD-COMPARE("a" "A" OT1 2).
           DISPLAY "L2AC=" FUNCTION STANDARD-COMPARE("a" A-ACC OT1 2).
      *> Level 3 — case counts.
           DISPLAY "L3AA=" FUNCTION STANDARD-COMPARE("a" "A" OT1 3).
      *> Levels 3 and 4 over a variable (punctuation) character.
           DISPLAY "L3HY=" FUNCTION STANDARD-COMPARE("a-b" "ab" OT1 3).
           DISPLAY "L4HY=" FUNCTION STANDARD-COMPARE("a-b" "ab" OT1 4).
      *> argument-4 omitted = the highest level defined (15.85.4 r1).
           DISPLAY "OMHY=" FUNCTION STANDARD-COMPARE("a-b" "ab" OT1).
      *> The three returned values (15.85.4 r6).
           DISPLAY "EQ=" FUNCTION STANDARD-COMPARE("abc" "abc" OT1).
           DISPLAY "GT=" FUNCTION STANDARD-COMPARE("b" "a" OT1).
           DISPLAY "RES=" FUNCTION STANDARD-COMPARE("resume" R-ACC OT1).
      *> The r4 operand rule.
           DISPLAY "TRAIL=" FUNCTION STANDARD-COMPARE("abc" "abc   " OT1).
           DISPLAY "SPCS=" FUNCTION STANDARD-COMPARE("    " " " OT1).
      *> r7 — the returned value is one character position long.
           MOVE FUNCTION LENGTH(FUNCTION STANDARD-COMPARE("a" "b" OT1)) TO LEN-R.
           DISPLAY "LEN=" LEN-R.
      *> The ordering-name is optional: the same comparison against the default table (15.85.3 r5).
           DISPLAY "DEF=" FUNCTION STANDARD-COMPARE("a" "A" 3).
           GOBACK.
END PROGRAM PB101SCMP.
