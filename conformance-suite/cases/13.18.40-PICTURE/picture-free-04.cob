*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb530-picture-editing-currency-placement
*> rules: [SR-13.18.40.3-26]
*> portable: unverified
*>---
      *> kb/Work PB530 - ISO 1989:2023 13.18.40.3 SR26, SECOND sentence: "For extended editing sign control,
      *> the currency symbol when used shall be either the leftmost symbol in character-string-1, optionally
      *> preceded by character-1, or the rightmost symbol in character-string-1 optionally followed by
      *> character-1." Like its first sentence, this one needs no rule of its own - Table 10 carries it, and
      *> a declared EDITING character-1 is TRANSPARENT to the walk (kb/Work PB528), which is exactly what
      *> makes the two LEGAL spellings legal (positive golden 2023/pb530_picture_editing_order_2023 entries
      *> E05 'L$999' and E06 '999$L'). This entry is the other half of that determination: transparency does
      *> not RESCUE a currency symbol that is neither leftmost nor rightmost. COBOL1935, 2023 only (the
      *> EDITING phrase is a COBOL-2023 introduction, Annex E.3.3 item 19).
      *>
      *> PC01 99$9L - the currency symbol is the third of five symbols. Assigned the leading-currency role
      *>     nothing may precede it but a leading sign; assigned the trailing-currency role nothing but a
      *>     trailing sign or CR/DB may follow it, and a '9' does.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB530PCP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PC01 PIC 99$9L EDITING L FOR NEGATIVE IS "(".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb530-picture-precedence-residue
*> rules: [SR-13.18.40.3-27]
*> portable: unverified
*>---
      *> kb/Work PB530 - ISO 1989:2023 13.18.40.3 SR27, carried BY Table 10 and pinned here with the rule's
      *> own named example: "No more than one of the following may be specified in character-string-1: a
      *> string of two or more symbols '+'; a string of two or more symbols '-'; a string of two or more
      *> currency symbols; a string of one or more symbols '*'; a string of one or more symbols 'Z'." NOTE 5
      *> names both controls - "the picture character-string +$$$ is valid, but ... +++$$$ is invalid" - and
      *> the compiler used to get the invalid one wrong in a way the missing diagnostic understates: it
      *> reported the digit positions of the '+' run ONLY and ignored the '$' run entirely, so every
      *> downstream consumer (the SR14 capacity gate, the MOVE geometry, FUNCTION LENGTH) was computed from a
      *> shape the standard does not define. Each entry is COBOL1935 - SR27 needs no rule of its own
      *> because Table 10's floating rows carry it - and SR27 is a syntax rule of every edition from 1985 on.
      *> The VALID control +$$$ is the positive golden 85/pb530_picture_floating_anchor_85 entry A09.
      *>
      *> PR01 +++$$$ - NOTE 5's own invalid string: two floating strings, a '+' string and a currency string.
      *>     Row floating-currency-left has a BLANK floating-sign-left column.
      *> PR02 ZZZ$$$ - the zero-suppression / floating-currency pair of the same rule (SR27's fifth bullet
      *>     counts a string of ONE or more 'Z', so a Z run and a currency run are already two of the five).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB530PRR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PR01 PIC +++$$$.
       01 PR02 PIC ZZZ$$$.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb6116-picture-two-extended-floating-strings
*> rules: [SR-13.18.40.3-27]
*> portable: unverified
*>---
      *> kb/Work PB6116 - ISO 1989:2023 13.18.40.3 SR27: "No more than one of the following may be specified in
      *> character-string-1: a string of two or more symbols '+'; ... a string of two or more currency symbols;
      *> ...", and NOTE 5 makes +++$$$ invalid. 13.18.40.5 GR6 names the extended editing sign control symbols
      *> among the floating insertion symbols, so a string of two or more of one character-1 is a floating
      *> insertion string as '+', '-' and the currency symbol's are, and a character-string holds one:
      *> PE01 LL99FF - the FF after the digits is a second floating string, of another character-1. Before
      *> kb/Work PB6116 it bound clean and MOVE -5 rendered " -0005", which no rule describes.
      *> PE02 LL9LL  - the same two strings of one character-1, a digit position between them.
      *> COBOL1934, 2023 only (the EDITING phrase is a COBOL-2023 introduction, Annex E.3.3 item 19).
      *> The positive sibling pb6116_picture_one_extended_floating_string_2023 holds the shape SR27 admits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6116NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PE01 PIC LL99FF EDITING L FOR NEGATIVE IS "-"
                EDITING F FOR NEGATIVE IS "-".
       01 PE02 PIC LL9LL EDITING L FOR NEGATIVE IS "-".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb6116_picture_one_extended_floating_string_2023
*> rules: [SR-13.18.40.3-27, GR-13.18.40.5-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB6116 - the shapes ISO 1989:2023 13.18.40.3 SR27 admits beside the refused
      *> negative/pb6116-picture-two-extended-floating-strings: ONE floating string of an extended editing sign
      *> control symbol (13.18.40.5 GR6), alone, or followed by one fixed occurrence of another character-1
      *> (SR24 allows one or two extended symbols; Annex D.24 uses LLLL9.99F).
      *>
      *> P01 LL99 with -5: the floating string LL is one sign position and one digit position; the digit
      *>     positions hold 005, the leading zero is replaced and the NEGATIVE literal floats to its left
      *>     => " -05".
      *> P02 LLLL9.99F with -5, F's NEGATIVE literal "-": a fixed F after the floating string; the five
      *>     digit positions (3 floating, 9, 99) hold 00500, the floating string shows blanks then the sign
      *>     next to the first nonzero digit, and the trailing F writes its own sign literal => "   -5.00-".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6116POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P01 PIC LL99 EDITING L FOR NEGATIVE IS "-".
       01 P02 PIC LLLL9.99F EDITING L FOR NEGATIVE IS "-"
                EDITING F FOR NEGATIVE IS "-".
       PROCEDURE DIVISION.
           MOVE -5 TO P01
           DISPLAY "P01=[" P01 "]"
           MOVE -5 TO P02
           DISPLAY "P02=[" P02 "]"
           GOBACK.
END PROGRAM PB6116POS.
*>--- test
*> id: pb530-picture-floating-left-of-point
*> rules: [SR-13.18.40.3-29]
*> portable: unverified
*>---
      *> kb/Work PB530 - ISO 1989:2023 13.18.40.3 SR29: "For floating insertion, at least one insertion
      *> symbol shall be specified to the left of the decimal point position." 13.18.40.5 rule 6 is why:
      *> it defines the IMAGE of a floating string only for one anchored left of the point - a) "represent
      *> any or all of the leading numeric character positions to the left of the decimal point position by
      *> the same insertion symbol", b) "represent all of the numeric character positions by the same
      *> insertion symbol", whose result "is the same as if the floating insertion editing were defined only
      *> to the left of the decimal point position". A string lying wholly to the RIGHT matches neither, so
      *> the standard derives no image for it, and every one of these used to bind and render one anyway:
      *> PIC .$$ turned MOVE 0.5 into ".00" and PIC V-- into "  ". Each entry is COBOL1934, and SR29 is a
      *> syntax rule of every edition from 1985 on, so all four reject.
      *>
      *> PF01 .$$   - the floating currency string with NOTHING to the left of the point. This is the
      *>     residue Table 10 cannot see: its right-of-point floating rows admit the decimal separator, so
      *>     the matrix says yes and only SR29 says no.
      *> PF02 V$$   - the same shape with the IMPLIED point (13.18.40.3 SR20 makes 'V' and '.' exclusive, so
      *>     the two spellings are one rule, not two).
      *> PF03 .++   - the floating-SIGN leg of the same rule.
      *> PF04 V--   - and its implied-point spelling.
      *> PF05 B.$$  - !! THE READING: "for floating insertion ... at least one insertion symbol" is the
      *>     FLOATING insertion symbol, not any insertion symbol. A simple insertion 'B' left of the point
      *>     leaves the floating string with no digit position of its own to the left of it, which is exactly
      *>     what rule 6 cannot edit.
      *> PF06 9.$$  - a shape that ALSO breaks Table 10 (no '9' may precede a right-of-point floating
      *>     currency symbol). The composition rules run before the precedence walk, so the message names
      *>     the specific rule rather than the table - this entry pins that order.
      *> PF07 999.++ - the same, on the floating-sign row.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB530FLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PF01 PIC .$$.
       01 PF02 PIC V$$.
       01 PF03 PIC .++.
       01 PF04 PIC V--.
       01 PF05 PIC B.$$.
       01 PF06 PIC 9.$$.
       01 PF07 PIC 999.++.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb3682-typedef-usage-no-sign-over-signed-picture
*> rules: [SR-13.18.40.3-31]
*> portable: unverified
*>---
      *> kb/Work PB3682 - ISO 13.18.40.3 SR31: "The symbol 'S' shall not be specified in character-string-1 when the NO SIGN phrase of the
      *> USAGE Clause is specified for the subject of the entry" (cite.py: OK  13.18.40.3 31)). The phrase is part of the clause
      *> 13.18.60.4 GR1 applies to each elementary item of a group, a TYPEDEF group included.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3682E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG TYPEDEF USAGE PACKED-DECIMAL WITH NO SIGN.
          05 A PIC S9.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb570-group-no-sign-signed-picture
*> rules: [SR-13.18.40.3-31]
*> portable: unverified
*>---
      *> ISO 13.18.40.3 SR31 - "The symbol 'S' shall not be specified in character-string-1 when the NO SIGN
      *> phrase of the USAGE Clause is specified for the subject of the entry", restated by 13.18.60.4 GR11
      *> ("The PICTURE character string of the data item shall not contain the symbol 'S'").
      *> The phrase here is written at the GROUP level, and 13.18.60.4 GR1 applies that clause "only to each
      *> elementary item in the group" - so W1 is the subject the NO SIGN phrase is specified for, and its
      *> PICTURE contains 'S'. The elementary spelling `01 W1 PIC S9(4) PACKED-DECIMAL WITH NO SIGN.` has drawn
      *> COBOL1566 since the phrase landed; this, its only other legal spelling, compiled CLEAN at every
      *> edition and laid W1 out with the signed 3-byte representation (kb/Work PB570).
      *> Rejected at all four editions: below 2023 the phrase ALSO draws its introduction gate (COBOL0900),
      *> but SR31 is edition-independent and fires alongside it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB570NEGSIGNED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GS USAGE PACKED-DECIMAL WITH NO SIGN.
           05  W1  PIC S9(4).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY W1
           STOP RUN.
*>--- test
*> id: pb570_group_no_sign
*> rules: [SR-13.18.40.3-31, GR-13.18.60.4-11]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 §2023:13.18.60.4 GR1 + GR11 — the USAGE clause's WITH NO SIGN phrase reaches an elementary
      *> item BY GROUP INHERITANCE exactly as it does when the entry writes the clause itself. GR1: "If the USAGE
      *> clause is specified or implied at a group level, it applies only to each elementary item in the group";
      *> GR11: "If the WITH NO SIGN phrase is specified the representation of the data item in the storage of the
      *> computer reserves no storage for representing any sign value ... the data item is always considered to
      *> have a zero, or positive value". The phrase is part of the clause, not a clause of its own — §2023:13.18.60.2
      *> prints it inside one alternative, `PACKED-DECIMAL [ WITH NO SIGN ]` — so it travels wherever that clause
      *> travels: down the group (EG, and EG2 two levels down), through a TYPE reference to a TYPEDEF that wrote
      *> it (§2023:13.18.57.4 GR1), and through the §2023:13.18.49.4 GR3 SAME-AS ancestor transform (SA).
      *> Widths DERIVED FROM THE RULE, not measured: PACKED-DECIMAL packs two digits per byte with a trailing sign
      *> nibble, so plain packed 9(n) is n/2+1 bytes and NO SIGN, reserving no sign storage, is ceil(n/2).
      *>   9(4): plain 3, NO SIGN 2.   9(6): NO SIGN 3.
      *> H shows the "nearest enclosing clause" half of GR1: H writes a plain PACKED-DECIMAL clause, so HL takes
      *> H's clause — sign nibble included, 3 bytes — and not GN's.
      *> Before kb/Work PB570 the phrase was read from the ENTRY'S OWN usageClause and adjudicated against the
      *> entry's own PICTURE, which a group header has not got: every inherited item kept the SIGNED layout with
      *> no diagnostic, so EG measured 3 against EL's 2 for one and the same description.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB570NS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TT TYPEDEF USAGE PACKED-DECIMAL WITH NO SIGN.
           05  TX  PIC 9(4).
       01  GRP USAGE PACKED-DECIMAL WITH NO SIGN.
           05  EG   PIC 9(4).
           05  SUBG.
               10  EG2  PIC 9(6).
       01  GPLAIN USAGE PACKED-DECIMAL.
           05  EP   PIC 9(4).
       01  GN USAGE PACKED-DECIMAL WITH NO SIGN.
           05  H    USAGE PACKED-DECIMAL.
               10  HL   PIC 9(4).
       01  EL  PIC 9(4) PACKED-DECIMAL WITH NO SIGN.
       01  RT  TYPE TT.
       01  SA  SAME AS EG.
       PROCEDURE DIVISION.
       MAIN.
           MOVE -42 TO EG
           DISPLAY "EG=" FUNCTION BYTE-LENGTH(EG) " V=" EG
           DISPLAY "EG2=" FUNCTION BYTE-LENGTH(EG2)
           DISPLAY "EP=" FUNCTION BYTE-LENGTH(EP)
           DISPLAY "HL=" FUNCTION BYTE-LENGTH(HL)
           DISPLAY "EL=" FUNCTION BYTE-LENGTH(EL)
           DISPLAY "TX=" FUNCTION BYTE-LENGTH(TX OF RT)
           DISPLAY "SA=" FUNCTION BYTE-LENGTH(SA)
           GOBACK.
END PROGRAM PB570NS.
*>--- test
*> id: pb64t6-picture-locale-constant-record
*> rules: [SR-13.18.40.3-32]
*> portable: unverified
*>---
      *> ISO 13.18.40.3 SR32 - "A format 2 PICTURE clause shall not be specified in a data item described with
      *> the CONSTANT RECORD clause, or in any data item subordinate to a data item described with the CONSTANT
      *> RECORD clause" - COBOL1673 names the rule for the SUBORDINATE half (the parent chain check;
      *> kb/Work PB64 T6).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T6CR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE FR IS "fr-FR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CR1 CONSTANT RECORD.
          05 F1 PIC Z9 LOCALE IS FR SIZE IS 4 VALUE 1.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb64t6-picture-locale-syntax
*> rules: [SR-13.18.40.3-33, SR-13.18.40.3-35, SR-13.18.40.3-36]
*> portable: unverified
*>---
      *> ISO 13.18.40.3 SR33-SR35 + 13.18.40.6 Table 11 - the format-2 picture syntax rules, one violating item
      *> per rule, each drawing COBOL1673 with the sub-rule named (kb/Work PB64 T6):
      *>   B1 SR33 - no 'Z' or '9' at all.  B2 Table 11 - a 'Z' follows a '9' (no 9 may precede any Z).
      *>   B3 SR35 - 32 digit positions.   B4 Table 11 - '+' is not the first symbol.
      *>   B5 Table 11 - the currency symbol after a digit.  B6 - a symbol outside {+ cs Z 9 .} (an 'X').
      *>   B7 - SIZE 0 (integer-1 gives the item's character positions, 13.18.40.4 GR17).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T6NS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE FR IS "fr-FR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC +$ LOCALE IS FR SIZE IS 4.
       01 B2 PIC Z9.Z9 LOCALE IS FR SIZE IS 8.
       01 B3 PIC 9(32) LOCALE IS FR SIZE IS 40.
       01 B4 PIC ZZ+9 LOCALE IS FR SIZE IS 6.
       01 B5 PIC 9$9 LOCALE IS FR SIZE IS 6.
       01 B6 PIC ZX9 LOCALE IS FR SIZE IS 6.
       01 B7 PIC ZZ9 LOCALE IS FR SIZE IS 0.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb4304-picture-string-31-at-85
*> rules: [SR-13.18.40.3-4]
*> portable: unverified
*>---
      *> kb/Work PB4304 - ISO 13.18.40.3 SR4 (63 in the 2023 text; 50 in the 2002 text's own SR4,
      *> 30 at COBOL-85 - VCR row 7.46).  31 written characters: one over the COBOL-85 bound of 30.
      *> It is a LENGTH error, so also under --permissive.  The positive twin is
      *> pb4304_picture_string_50_2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4304PICTURESTRING31AT85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       PROCEDURE DIVISION.
           DISPLAY "X".
           STOP RUN.
*>--- test
*> id: pb4304-picture-string-51-below-2014
*> rules: [SR-13.18.40.3-4]
*> portable: unverified
*>---
      *> kb/Work PB4304 - ISO 13.18.40.3 SR4 (63 in the 2023 text; 50 in the 2002 text's own SR4,
      *> 30 at COBOL-85 - VCR row 7.46).  51 written characters: one over the COBOL-2002 bound of 50 (and over the COBOL-85 bound of 30).
      *> It is a LENGTH error, so also under --permissive.  The positive twin is
      *> pb4304_picture_string_63_2014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4304PICTURESTRING51BELOW2014.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       PROCEDURE DIVISION.
           DISPLAY "X".
           STOP RUN.
