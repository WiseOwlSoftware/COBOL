      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2002-special-names-dynamic-length-structure
      *> rules: [2002-FMT-12.2.6.1]
      *> portable: unverified
      *>---
      *> §2002:12.2.6.1 - the 2002 general format of the SPECIAL-NAMES
      *> paragraph has no DYNAMIC LENGTH STRUCTURE clause: its clauses
      *> are the switch, feature and device entries, ALPHABET, SYMBOLIC
      *> CHARACTERS, LOCALE, ORDER TABLE, CLASS, CURRENCY SIGN,
      *> DECIMAL-POINT, CURSOR and CRT STATUS. A paragraph holding a
      *> DYNAMIC LENGTH STRUCTURE clause is therefore outside the 2002
      *> format and is refused at --std 2002. The 2002 clauses written in
      *> the 2002 order are accepted by g2002_special_names_full_format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SPN09.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DYNAMIC LENGTH STRUCTURE DS-SHORT IS SHORT PREFIXED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY W1.
           STOP RUN.
      *>--- test
      *> id: g2002_special_names_full_format
      *> rules: [2002-FMT-12.2.6.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.2.6.1 - the 2002 general format of the SPECIAL-NAMES
      *> paragraph, written with its clauses in the order the 2002 format
      *> prints them: switch-name entries (ON and OFF STATUS), a
      *> feature-name entry, a device-name entry, alphabet-name-clauses
      *> (STANDARD-1, a literal-phrase with THRU and ALSO, FOR NATIONAL
      *> UTF-16, NATIVE, LOCALE), symbolic-characters-clauses (FOR
      *> ALPHANUMERIC ... IN, plural ARE), LOCALE, ORDER TABLE, CLASS
      *> (FOR ALPHANUMERIC, FOR NATIONAL, integer literals IN
      *> alphabet-name-4), CURRENCY SIGN ... WITH PICTURE SYMBOL,
      *> DECIMAL-POINT IS COMMA, and one closing period. CURSOR and CRT
      *> STATUS are left out: they depend on the processor's screen
      *> functionality (§2002:B.3 item 1).
      *> Each line can fail: the program must compile with every clause
      *> in that order, and each DISPLAY shows a clause took effect.
      *> AMT: currency string EUR (literal-7) under picture symbol U
      *> (literal-8) as a fixed insertion character, decimal point
      *> comma: 12,5 edits to EUR012,50 (§2002:12.2.6.3 GR13 and GR14).
      *> STAR: position 43 of STANDARD-1 (ISO/IEC 646) is the asterisk.
      *> DIGX: positions 49 through 58 of STANDARD-1 are 0 through 9, so
      *> "5" is in the class and "A" is not. HEXD, NATD: literal ranges.
      *> SW1: exactly one of its ON and OFF condition-names is true,
      *> whichever status the implementor gives the switch.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SPN08.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON OFF STATUS IS SW1-OFF
           SWITCH-2 OFF STATUS IS SW2-OFF
           C01 IS TOP-PAGE
           CONSOLE IS CONS
           ALPHABET STD1 FOR ALPHANUMERIC IS STANDARD-1
           ALPHABET MYSEQ IS "Z" THRU "A" "0" ALSO "1"
           ALPHABET NAT16 FOR NATIONAL IS UTF-16
           ALPHABET NATIV IS NATIVE
           ALPHABET LOCAL IS LOCALE LOC1
           SYMBOLIC CHARACTERS FOR ALPHANUMERIC BEL IS 8 IN STD1
           SYMBOLIC CHARACTERS STAR ARE 43 IN STD1
           LOCALE LOC1 IS "en_US"
           ORDER TABLE ORD1 IS "ISO14651_2001_TABLE1"
           CLASS HEXD FOR ALPHANUMERIC IS "0" THRU "9" "A" THRU "F"
           CLASS NATD FOR NATIONAL IS N"0" THRU N"9"
           CLASS DIGX IS 49 THRU 58 IN STD1
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AMT  PIC U999,99.
       01  H1   PIC X VALUE "C".
       01  N1   PIC N VALUE N"7".
       01  D1   PIC X VALUE "5".
       01  D2   PIC X VALUE "A".
       01  S1   PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE 12,5 TO AMT.
           DISPLAY "AMT [" AMT "]".
           IF H1 IS HEXD DISPLAY "HEXD YES" ELSE DISPLAY "HEXD NO".
           IF N1 IS NATD DISPLAY "NATD YES" ELSE DISPLAY "NATD NO".
           IF D1 IS DIGX DISPLAY "DIGX 5 YES" ELSE DISPLAY "DIGX 5 NO".
           IF D2 IS DIGX DISPLAY "DIGX A YES" ELSE DISPLAY "DIGX A NO".
           MOVE STAR TO S1.
           DISPLAY "STAR [" S1 "]".
           IF (SW1-ON AND NOT SW1-OFF) OR (SW1-OFF AND NOT SW1-ON)
               DISPLAY "SW1 ONE-OF"
           ELSE
               DISPLAY "SW1 BOTH-OR-NEITHER".
           DISPLAY "DONE" UPON CONS.
           GOBACK.
       END PROGRAM G2SPN08.
      *>--- test
      *> id: g2002_special_names_reach_contained_program
      *> rules: [2002-GR-12.2.6.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.2.6.3 GR1 - "All clauses specified in the SPECIAL-NAMES
      *> paragraph of a source unit that contains other source units
      *> apply to each directly or indirectly contained source unit. The
      *> condition-names, mnemonic-names, locale-names, class-names,
      *> currency signs and symbols, alphabet-names, and
      *> symbolic-characters specified in the SPECIAL-NAMES paragraph of
      *> the containing source unit may be referenced from any directly
      *> or indirectly contained source unit."
      *> G2SPN10 declares the names; G2SPN03I (directly contained) and
      *> G2SPN03J (indirectly contained, inside G2SPN03I) have no
      *> configuration section and reference them:
      *>   SYM=B     symbolic-character SC-B, ordinal 67 of STANDARD-1
      *>             (ISO/IEC 646: B), displayed UPON the container's
      *>             device mnemonic-name CONS;
      *>   CLASS-YES class-name ABC ("A" THRU "C") holds "AB";
      *>   ALPHA-YES alphabet-name STD1 in a class condition: "AB" is in
      *>             the ISO/IEC 646 coded character set;
      *>   AMT       the container's currency string EUR at its currency
      *>             symbol U: 12.5 into U999.99 is EUR012.50;
      *>   SW1-ONE   exactly one of the switch's condition-names holds;
      *>   J-SYM=B   the same names reach the indirectly contained unit.
      *> The feature mnemonic-name TOP-PAGE is referenced from the
      *> contained unit's SEND statement (an output CD; 2002 communication
      *> facility), placed after GOBACK so no message control system is
      *> needed: the leg fails if the name does not resolve there.
      *> Locale-names reaching a contained program are run at 2002 by
      *> cases/12.3.7-SPECIAL-NAMES/pb64t1_locale_scope_and_return.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SPN10.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON OFF STATUS IS SW1-OFF
           C01 IS TOP-PAGE
           CONSOLE IS CONS
           ALPHABET STD1 IS STANDARD-1
           SYMBOLIC CHARACTERS SC-B IS 67 IN STD1
           CLASS ABC IS "A" THRU "C"
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
       PROCEDURE DIVISION.
       P-OUTER.
           CALL "G2SPN03I".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SPN03I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-B  PIC X.
       01  W-AB PIC XX VALUE "AB".
       01  AMT  PIC U999.99.
       01  MSG  PIC X(10) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           STATUS KEY IS OUT-ST
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       P-INNER.
           MOVE SC-B TO W-B.
           DISPLAY "SYM=" W-B UPON CONS.
           IF W-AB IS ABC
               DISPLAY "CLASS-YES"
           ELSE
               DISPLAY "CLASS-NO".
           IF W-AB IS STD1
               DISPLAY "ALPHA-YES"
           ELSE
               DISPLAY "ALPHA-NO".
           MOVE 12.5 TO AMT.
           DISPLAY "AMT [" AMT "]".
           IF (SW1-ON AND NOT SW1-OFF) OR (SW1-OFF AND NOT SW1-ON)
               DISPLAY "SW1-ONE"
           ELSE
               DISPLAY "SW1-BOTH-OR-NEITHER".
           CALL "G2SPN03J".
           GOBACK.
       P-SEND.
           SEND OUT-CD FROM MSG WITH EMI
               AFTER ADVANCING TOP-PAGE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SPN03J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-B  PIC X.
       PROCEDURE DIVISION.
       P-J.
           MOVE SC-B TO W-B.
           DISPLAY "J-SYM=" W-B UPON CONS.
           GOBACK.
       END PROGRAM G2SPN03J.
       END PROGRAM G2SPN03I.
       END PROGRAM G2SPN10.
      *>--- test
      *> id: g2002_currency_string_and_symbol
      *> rules: [2002-GR-12.2.6.3-13]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.2.6.3 GR13 - the CURRENCY SIGN clause gives a currency
      *> string "placed into numeric-edited data items when they are used
      *> as receiving items and de-edited from the data item when it is
      *> used as a sending item"; "Literal-7 represents the value of the
      *> currency string"; "If the CURRENCY SIGN clause is specified with
      *> the PICTURE SYMBOL phrase, literal-8 is used as the currency
      *> symbol"; without it "literal-7 is used as the currency symbol";
      *> "If the currency symbol is a lowercase letter, it is treated as
      *> its uppercase equivalent."
      *> Clause 1: string EUR, symbol literal-8 "g". Clause 2: no PICTURE
      *> SYMBOL, so "u" is both the string and the symbol. Each picture
      *> uses its symbol once, as a fixed insertion character; the first
      *> currency symbol adds the length of the currency string to the
      *> item (§2002:13.16.38.3 GR13d).
      *>   G-UP  PIC G999.99, G-LO PIC g999.99: 12.5 -> EUR012.50 both,
      *>         since the lowercase symbol g is treated as G.
      *>   U-UP  PIC U999.99, U-LO PIC u999.99: 12.5 -> u012.50 both:
      *>         the string is literal-7 "u" as written (lowercase), the
      *>         symbol u is treated as U.
      *>   N     MOVE G-UP TO a PIC 9(4)V99 item: de-editing removes EUR,
      *>         value 12.50, tested by a comparison (the DISPLAY form
      *>         of a V item is the implementor's, §2002:14.8.10.3 GR1)
      *>         (§2002:14.8.24.3 GR4b).
      *>   Z     MOVE G-UP TO a PIC ZZZ9.99 item: de-edited then edited,
      *>           12.50.
      *> A leg fails if the string or symbol is taken from the wrong
      *> literal, if a lowercase symbol is not matched to its uppercase
      *> form (the picture would be refused or edited as another symbol),
      *> or if the currency string is not removed on de-editing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SPN07.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "g"
           CURRENCY SIGN IS "u".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G-UP PIC G999.99.
       01  G-LO PIC g999.99.
       01  U-UP PIC U999.99.
       01  U-LO PIC u999.99.
       01  N    PIC 9(4)V99.
       01  Z    PIC ZZZ9.99.
       PROCEDURE DIVISION.
           MOVE 12.5 TO G-UP G-LO U-UP U-LO.
           DISPLAY "G-UP [" G-UP "]".
           DISPLAY "G-LO [" G-LO "]".
           DISPLAY "U-UP [" U-UP "]".
           DISPLAY "U-LO [" U-LO "]".
           MOVE G-UP TO N.
           IF N = 12.5
               DISPLAY "N=12.50"
           ELSE
               DISPLAY "N-WRONG".
           MOVE G-UP TO Z.
           DISPLAY "Z=[" Z "]".
           GOBACK.
       END PROGRAM G2SPN07.
      *>--- test
      *> id: g2spn01_locale_order_literal_classes
      *> rules: [2002-SR-12.2.6.2-10]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR10 - literal-4 (LOCALE) and literal-9 (ORDER
      *> TABLE) of the classes the rule names are accepted and work.
      *>   cite.py --check "§2002:12.2.6.2 SR10" "Literal-4 and literal-9
      *>   shall be alphanumeric or national literals" -> OK
      *> The rule is a restriction (no granting word); its refusal legs
      *> are g2spn02-locale-literal-numeric and
      *> g2spn03-order-table-literal-numeric. This positive case writes
      *> each class the rule ALLOWS: LOCALE LA with an alphanumeric
      *> literal-4, LOCALE LN with a national literal-4, ORDER TABLE OT1
      *> with an alphanumeric literal-9. A compiler that over-applied
      *> SR10 (refusing a national literal-4, say) fails the compile.
      *> DERIVATION OF THE EXPECTED OUTPUT:
      *>   EQ - §2002:15.69.3 RV6: the returned value is "=" "if the
      *>     arguments compare equal" (cite.py OK); "abc" and "abc" are
      *>     the same string, so they compare equal under whatever
      *>     table and level is used (RV5) => EQ==. This does not show
      *>     that OT1 is in effect: §2002:12.2.6.3 GR17 leaves the
      *>     content of literal-9 to the implementor (cite.py OK), and
      *>     the content written here names a 2020 table, not a
      *>     14651:2001 table.
      *>   LEN - §2002:15.69.3 RV7 "The length of the returned value is
      *>     1" (cite.py OK) => LEN=1
      *> The run lines show only that the program compiled and ran:
      *> "abc" against "abc" is "=" under any table (RV5, RV6), and an
      *> unresolved literal-9 also returns "=" with EC-ORDER-NOT-
      *> SUPPORTED unchecked (implementor choice, DOC-A.1-42). The case
      *> fails only if a literal class that SR10 allows (alphanumeric
      *> or national literal-4, alphanumeric literal-9) is refused at
      *> compile time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SPN01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LA IS "fr-FR"
           LOCALE LN IS N"fr-FR"
           ORDER TABLE OT1 IS "ISO 14651_2020_TABLE1".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LEN-R       PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "EQ=" FUNCTION STANDARD-COMPARE("abc" "abc" OT1).
           MOVE FUNCTION LENGTH(FUNCTION STANDARD-COMPARE("a" "b" OT1))
             TO LEN-R.
           DISPLAY "LEN=" LEN-R.
           GOBACK.
       END PROGRAM G2SPN01.
      *>--- test
      *> id: g2spn02-locale-literal-numeric
      *> rules: [2002-SR-12.2.6.2-10]
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR10 - a numeric literal-4 is refused.
      *>   cite.py --check "§2002:12.2.6.2 SR10" "Literal-4 and literal-9
      *>   shall be alphanumeric or national literals" -> OK
      *> LOCALE L1 IS 123 writes literal-4 as a numeric literal, a class
      *> the rule excludes; everything else is legal (the accepted twin
      *> is g2spn01_locale_order_literal_classes), so the only defect is
      *> the literal class. Expected: a diagnostic at the LOCALE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SPN05.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS 123.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X".
           STOP RUN.
      *>--- test
      *> id: g2spn03-order-table-literal-numeric
      *> rules: [2002-SR-12.2.6.2-10]
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR10 - a numeric literal-9 is refused.
      *>   cite.py --check "§2002:12.2.6.2 SR10" "Literal-4 and literal-9
      *>   shall be alphanumeric or national literals" -> OK
      *> ORDER TABLE OT1 IS 5 writes literal-9 as a numeric literal, a
      *> class the rule excludes; the same clause with an alphanumeric
      *> literal is accepted (g2spn01_locale_order_literal_classes), so
      *> the only defect is the literal class. Expected: a diagnostic at
      *> the ORDER TABLE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SPN06.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE OT1 IS 5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X".
           STOP RUN.
      *>--- test
      *> id: g2002-alphanumeric-currency-string-national-refused
      *> rules: [2002-SR-12.2.6.2-24]
      *>---
      *> §2002:12.2.6.2 SR24 - "If literal-7 is of class alphanumeric,
      *>   the associated currency symbol may be used only to define a
      *>   numeric-edited item with usage display."  The CURRENCY SIGN
      *>   clause writes the alphanumeric literal "USD", so the symbol
      *>   U may not define the national item NC2; a COBOL-2002
      *>   compiler must refuse it, and accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DCS02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NC2 PIC U9.99 USAGE NATIONAL.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED"
           STOP RUN.
      *>--- test
      *> id: g2002-default-currency-sign-national-edited
      *> rules: [2002-SR-12.2.6.2-24]
      *> accept: [2002]
      *>---
      *> §2002:12.2.6.2 SR24 - "If literal-7 is of class alphanumeric,
      *>   the associated currency symbol may be used only to define a
      *>   numeric-edited item with usage display. If literal-7 is of
      *>   class national, the associated currency symbol may be used
      *>   only to define a numeric-edited item with usage national."
      *>   The rule is about a literal-7 that a CURRENCY SIGN clause
      *>   writes. This unit has no CURRENCY SIGN clause and
      *>   COBOL-2002 has no rule that implies one (the implied clause
      *>   is a COBOL-2014 rule, §2014:12.3.6.2 SR25), so '$' is the
      *>   default currency sign and has no literal-7 for SR24 to
      *>   confine to usage display.
      *> §2002:13.16.38.3 GR2 - when the usage of the item being edited
      *>   is national, the inserted characters are national
      *>   characters, so NC5 edits 1.25 as the five national
      *>   characters $1.25, exactly as the display item DC5 edits it
      *>   as five alphanumeric ones.
      *> Fails if '$' is refused on the national item: the compile
      *> would stop, and neither line is displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DCS01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NC5 PIC $9.99 USAGE NATIONAL.
       01  DC5 PIC $9.99.
       01  AX  PIC X(5).
       PROCEDURE DIVISION.
           MOVE 1.25 TO NC5 DC5
           MOVE NC5 TO AX
           DISPLAY "NC5=" AX
           DISPLAY "DC5=" DC5
           GOBACK.
       END PROGRAM G2DCS01.
      *>--- test
      *> id: g2002-feature-mnemonic-in-display
      *> rules: [2002-SR-12.2.6.2-6]
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR6 - "Mnemonic-name-2 may be specified only in
      *> the SEND and WRITE statements." TOP-PAGE names the feature C01,
      *> so naming it in the UPON phrase of a DISPLAY statement violates
      *> SR6 and is refused. The permitted SEND and WRITE are accepted by
      *> g2002_feature_mnemonic_send_and_write.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SPN13.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS TOP-PAGE.
       PROCEDURE DIVISION.
           DISPLAY "X" UPON TOP-PAGE.
           STOP RUN.
      *>--- test
      *> id: g2002-feature-mnemonic-in-set
      *> rules: [2002-SR-12.2.6.2-6]
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR6 - "Mnemonic-name-2 may be specified only in
      *> the SEND and WRITE statements." TOP-PAGE names the feature C01,
      *> so naming it in a SET statement violates SR6 and is refused.
      *> The permitted SEND and WRITE are accepted by
      *> g2002_feature_mnemonic_send_and_write.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SPN12.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS TOP-PAGE.
       PROCEDURE DIVISION.
           SET TOP-PAGE TO ON.
           STOP RUN.
      *>--- test
      *> id: g2002_feature_mnemonic_send_and_write
      *> rules: [2002-SR-12.2.6.2-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR6 - "Mnemonic-name-2 may be specified only in
      *> the SEND and WRITE statements." Mnemonic-name-2 is the name a
      *> feature-name entry (here C01 IS TOP-PAGE) gives a feature
      *> (§2002:12.2.6.1). The rule grants both statements, so both are
      *> written and must compile: WRITE ... AFTER ADVANCING TOP-PAGE,
      *> which runs, and SEND ... BEFORE ADVANCING TOP-PAGE on an output
      *> CD (the communication facility, §2002:A.2.6), which follows the
      *> STOP RUN so that no message control system is needed: SR6 is a
      *> syntax rule, and the SEND leg fails if the compiler refuses the
      *> feature mnemonic there. The CD draws the obsolete warning.
      *> Other statements are refused at 2002 by the cases
      *> g2002-feature-mnemonic-in-set and g2002-feature-mnemonic-in-display.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SPN11.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS TOP-PAGE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFX ASSIGN TO "G2SPN11.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PFX.
       01  PR PIC X(5).
       WORKING-STORAGE SECTION.
       01  MSG PIC X(10) VALUE "HELLO".
       01  FS  PIC XX.
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           STATUS KEY IS OUT-ST
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       P-MAIN.
           OPEN OUTPUT PFX.
           MOVE "LINE1" TO PR.
           WRITE PR AFTER ADVANCING TOP-PAGE.
           CLOSE PFX.
           DISPLAY "WRITE-OK".
           GOBACK.
       P-SEND.
           SEND OUT-CD FROM MSG WITH EMI
               BEFORE ADVANCING TOP-PAGE.
       END PROGRAM G2SPN11.
