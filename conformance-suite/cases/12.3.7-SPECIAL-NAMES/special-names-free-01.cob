*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb2533-special-names-reserved-word-clause
*> rules: [FMT-12.3.7.2]
*> portable: unverified
*>---
      *> kb/Work PB2533 - a RESERVED word written as an entry of the CLOSED ISO 12.3.7.2 general format
      *> (cite.py --check 12.3.7.2 "SPECIAL-NAMES" -> OK, General format) is refused BY NAME, as an ordinary
      *> word run is (pb829-special-names-unrecognized-clause).  It used to be a bare "COBOL0001: unexpected
      *> 'GLOBAL'" reported several rules up, in the compilation unit, because the paragraph's entry loop may
      *> END and the parser left it before the word failed.  Two closed lists are open at GLOBAL - the
      *> paragraph's entries and the configuration section's paragraphs - and the INNERMOST one names it: the
      *> word is written inside the SPECIAL-NAMES paragraph.  COBOL1970, at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2533SN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb2727-special-names-period-missing
*> rules: [FMT-12.3.7.2]
*> portable: unverified
*>---
      *> kb/Work PB2727 - ISO 12.3.7.2 closes a SPECIAL-NAMES paragraph that holds clauses with a
      *> separator period after the last one (5.2.1).  A paragraph with none before the DATA DIVISION
      *> header compiled clean at every edition; it is refused by name at its last clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N2727SM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEXD IS "0" THRU "9"
           DECIMAL-POINT IS COMMA
       DATA DIVISION.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb2727-special-names-period-per-clause
*> rules: [FMT-12.3.7.2]
*> portable: unverified
*>---
      *> kb/Work PB2727 - ISO 12.3.7.2 prints ONE separator period after the SPECIAL-NAMES clauses
      *> (12.3.7.3 SR31 lets one of the paragraph's two periods go only when no clause is written), and
      *> 5.2.1 binds the punctuation a general format prints.  A period after the CLASS clause compiled
      *> clean at every edition; it is refused by name at that inner period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N2727SP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEXD IS "0" THRU "9".
           DECIMAL-POINT IS COMMA.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb716-special-names-bare-word
*> rules: [FMT-12.3.7.2]
*> portable: unverified
*>---
      *> kb/Work PB716 - a BARE WORD is no SPECIAL-NAMES entry.  ISO 12.3.7.2 (rendered, PDF p320 / folio 290)
      *> prints three implementor-name arms and every one has a REQUIRED continuation: the switch-name arm's is
      *> in braces (IS mnemonic-name-1 [status phrases] | {status phrases}), and the feature-name and
      *> device-name arms require IS mnemonic-name.  The grammar spelled the entry
      *> `cobolWord (IS? cobolWord)? switchOnClause? switchOffClause?` - minimum spelling ONE word - inside the
      *> unbounded entry loop, so any word left over after a clause became a complete, silent entry: this
      *> program compiled and ran at every edition, ZOTZOT simply discarded.  The word now reaches the
      *> closed-format error production and is named (COBOL1970).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB716BARE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS DIGITS IS "0" THRU "9" ZOTZOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "0".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A IS DIGITS DISPLAY "SHOULD NOT COMPILE".
           STOP RUN.
*>--- test
*> id: pb716_class_for_position
*> rules: [FMT-12.3.7.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB716 - the CLASS clause's FOR phrase at its PRINTED position.  ISO 12.3.7.2 (rendered from the
      *> printed page, PDF p320 / folio 290) prints
      *>     CLASS class-name-1 [ FOR { ALPHANUMERIC | NATIONAL } ]
      *>         IS { literal-5 [ { THROUGH | THRU } literal-6 ] } ... [ IN alphabet-name-4 ]
      *> - the FOR group is on the CLASS line, BETWEEN class-name-1 and IS.  The grammar used to spell it AFTER
      *> the literals, so the printed form below was refused (COBOL0305 at FOR) and the unprinted
      *> `CLASS X IS "0" NATIONAL` compiled.  FOR is not underlined (8.3.2.4.3 - an optional word), so HEXU
      *> omits it.  The FOR phrase is a COBOL-2002 introduction (the national class entered with 2002), so
      *> this is the introducing edition; the negative below it is the version matrix's.
      *> Expected: "C" is in 0-9/A-F; "g" is not (12.3.7.4 GR12 - the class is exactly the listed characters).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB716CLASSFOR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEXA FOR ALPHANUMERIC IS "0" THRU "9" "A" THRU "F"
           CLASS HEXU ALPHANUMERIC IS "0" THRU "9" "A" THRU "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC X VALUE "C".
       01 D2 PIC X VALUE "g".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF D1 IS HEXA DISPLAY "D1-HEXA=YES" ELSE DISPLAY "D1-HEXA=NO".
           IF D2 IS HEXA DISPLAY "D2-HEXA=YES" ELSE DISPLAY "D2-HEXA=NO".
           IF D1 IS HEXU DISPLAY "D1-HEXU=YES" ELSE DISPLAY "D1-HEXU=NO".
           GOBACK.
END PROGRAM PB716CLASSFOR.
*>--- test
*> id: pb790-alphabet-through-with-also
*> rules: [FMT-12.3.7.2]
*> portable: unverified
*>---
      *> kb/Work PB790 - ONE ALPHABET literal-phrase entry may carry a THROUGH range OR ALSO operands, never
      *> both.  The literal-phrase figure (ISO 12.3.7.2, RENDERED - PDF p321 / folio 291) stacks
      *> `{THROUGH|THRU} literal-2` and `{ALSO literal-3}...` inside ONE pair of square brackets with no
      *> choice indicators, and 5.2.6.2 lets a bracket supply "one of the alternatives contained within the
      *> brackets".  This entry compiled clean at every edition and the ALSO operand "D" was silently dropped:
      *> it kept an UNSPECIFIED position above "A" (12.3.7.4 GR7 k3) instead of sharing "A"'s, so the IF below
      *> printed ABOVE.  There is no merged reading - GR7 k5 (THROUGH) and k6 (ALSO) place operands by
      *> incompatible rules - so the entry is refused by name: COBOL2242.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB790TA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE IS ALF.
       SPECIAL-NAMES.
           ALPHABET ALF IS "A" THRU "C" ALSO "D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X VALUE "D".
       01 A PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF D > A DISPLAY "ABOVE" ELSE DISPLAY "NOT ABOVE".
           STOP RUN.
*>--- test
*> id: pb829-special-names-unrecognized-clause
*> rules: [FMT-12.3.7.2]
*> portable: unverified
*>---
      *> kb/Work PB829 - the CLOSED ISO 12.3.7.2 general format.  ONE grammar rule -
      *> `genericClause : IDENTIFIER (IDENTIFIER|literal)*`, described in the grammar as a
      *> "vendor/extension hook" - was wired into SIX sites spanning EIGHT closed general formats, and
      *> every one of them swallowed any word run the format does not define, at every edition and every
      *> strictness, with no diagnostic anywhere.  This program compiled CLEAN and RAN, with WIBBLE simply
      *> discarded.  ISO 4.2.2 makes a general format the definition of what may be written ("An
      *> implementation shall provide a warning mechanism ... to indicate violations of the general formats
      *> and the explicit syntax rules of standard COBOL"), so the word is now NAMED: COBOL1970.
      *> The 12.3.7.2 clause list was RENDERED from the printed page (PDF p320 / folio 290) before it was
      *> closed - closing a list against the lossy OCR diagram would REJECT LEGAL SOURCE, which is strictly
      *> worse than the silence it replaces.
      *> Rejected at 85 as well as 2023: the general format is a closed list in every edition of the
      *> standard, and neither WIBBLE nor WOBBLE is a reserved word at any of them.
      *> The residue here carries a LITERAL deliberately.  The printed format's third arm is
      *> `device-name-1 IS mnemonic-name-3` with IS un-underlined, so a bare TWO-WORD entry is
      *> shape-legal and what refuses it is 12.3.7.3 SR8 (the implementor specifies the available
      *> names) - a SEMANTIC rule, not this general format.  No arm of the format admits a literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB829SN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           WIBBLE "WOBBLE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb977-special-names-for-trailing
*> rules: [FMT-12.3.7.2]
*> portable: unverified
*>---
*> kb/Work PB977 - ISO 12.3.7.2 prints the FOR phrase in ONE position: "ALPHABET alphabet-name-2 FOR
*> NATIONAL IS ..." - after the name, before IS.  Written AFTER the definition it is a spelling no
*> edition prints and no dialect owns; it used to compile clean as a "historical superset" while the
*> same postfix on the CLASS clause drew a bare parse error.  Expected: COBOL2315 at every edition.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB977NEG.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET A2 IS NATIVE FOR NATIONAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AX PIC X(2) VALUE "12".
PROCEDURE DIVISION.
    DISPLAY AX
    STOP RUN.
*>--- test
*> id: pb2727_paragraph_single_period
*> rules: [FMT-12.3.7.2, FMT-12.3.8.2, FMT-12.4.6.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB2727 - the I-O-CONTROL, SPECIAL-NAMES and REPOSITORY paragraphs each print ONE
      *> separator period after their entries (ISO 12.4.6.2, 12.3.7.2, 12.3.8.2; 5.2.1 binds the
      *> punctuation a general format prints).  Each paragraph below writes several entries and that one
      *> closing period, and the program compiles and runs: the CLASS and SYMBOLIC CHARACTERS clauses
      *> of one SPECIAL-NAMES sentence both take effect, as do both intrinsic specifiers of one
      *> REPOSITORY sentence (each name usable without the word FUNCTION, 12.3.8.4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2727MN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS DIGITS-ONLY IS "0" THRU "9"
           SYMBOLIC CHARACTERS LETTER-A IS 66.
       REPOSITORY.
           FUNCTION UPPER-CASE INTRINSIC
           FUNCTION REVERSE INTRINSIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "P2727F1.dat".
           SELECT F2 ASSIGN TO "P2727F2.dat".
           SELECT F3 ASSIGN TO "P2727F3.dat".
           SELECT F4 ASSIGN TO "P2727F4.dat".
       I-O-CONTROL.
           SAME AREA FOR F1 F2
           SAME RECORD AREA FOR F3 F4.
       DATA DIVISION.
       FILE SECTION.
       FD F1. 01 R1 PIC X(4).
       FD F2. 01 R2 PIC X(4).
       FD F3. 01 R3 PIC X(4).
       FD F4. 01 R4 PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-NUM  PIC X(3) VALUE "123".
       01 WS-TEXT PIC X(3).
       PROCEDURE DIVISION.
           IF WS-NUM IS DIGITS-ONLY
               DISPLAY "CLASS OK"
           END-IF
           DISPLAY "SYMBOLIC " LETTER-A
           MOVE UPPER-CASE("abc") TO WS-TEXT
           DISPLAY WS-TEXT
           MOVE REVERSE("abc") TO WS-TEXT
           DISPLAY WS-TEXT
           GOBACK.
END PROGRAM P2727MN.
*>--- test
*> id: pb64t1_locale_scope_and_return
*> rules: [GR-12.3.7.4-1, GR-14.6.6-9]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> ISO 12.3.7.4 GR1 — "All clauses specified in the SPECIAL-NAMES paragraph of a source unit that contains other
      *> source units apply to each directly or indirectly contained source unit" (locale-names and alphabets reach the
      *> contained program) — and 14.6.6 r9 — "Upon return of control from another COBOL runtime element, the locale in
      *> effect for each locale category at the time of exit from the returning runtime element becomes the current
      *> locale for that category" (a callee's SET LOCALE is NOT unwound; the NOTE puts save/restore on the callee).
      *> kb/Work PB64 T1.
      *>
      *> What each line proves:
      *>   OUTER-1 — the containing program under the root order: "nz" > "ñu".
      *>   INNER   — the CONTAINED program (no CONFIGURATION SECTION of its own, 12.3.3 SR1) references the container's
      *>             locale-name ES and collates under the container's PCS (GR1); its comparison after its own
      *>             SET LOCALE LC_COLLATE TO ES is Spanish: "nz" < "ñu".
      *>   OUTER-2 — back in the container WITHOUT any SET of its own, the comparison is Spanish too (r9: the
      *>             callee's switch stands for the run unit).
      *>   OUTER-3 — the container restores the root explicitly (LC_COLLATE TO USER-DEFAULT).
      *> Non-ASCII appears only inside literals (UTF-8 source); every DISPLAY is ASCII.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T1OUTER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS CUR.
       SPECIAL-NAMES.
           ALPHABET CUR IS LOCALE
           LOCALE ES IS "es-ES".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A               PIC X(2) VALUE "nz".
       01  B               PIC X(2) VALUE "ñu".
       01  VERDICT         PIC X.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM CMP
           DISPLAY "OUTER-1=" VERDICT
           CALL "PB64T1INNER"
           PERFORM CMP
           DISPLAY "OUTER-2=" VERDICT
           SET LOCALE LC_COLLATE TO USER-DEFAULT
           PERFORM CMP
           DISPLAY "OUTER-3=" VERDICT
           STOP RUN.
       CMP.
           IF A < B MOVE "<" TO VERDICT ELSE MOVE ">" TO VERDICT END-IF.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T1INNER.
      *> No CONFIGURATION SECTION here (12.3.3 SR1): the container's LOCALE ES, ALPHABET CUR and PROGRAM COLLATING
      *> SEQUENCE apply to this contained program (12.3.7.4 GR1 / 12.3.4 GR1).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A               PIC X(2) VALUE "nz".
       01  B               PIC X(2) VALUE "ñu".
       PROCEDURE DIVISION.
       MAIN.
           SET LOCALE LC_COLLATE TO ES
           IF A < B DISPLAY "INNER=<" ELSE DISPLAY "INNER=>" END-IF
           EXIT PROGRAM.
       END PROGRAM PB64T1INNER.
       END PROGRAM PB64T1OUTER.
*>--- test
*> id: pb64t6_locale_edit_dpc
*> rules: [GR-12.3.7.4-14]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> PB64 T6 — DECIMAL-POINT IS COMMA is INERT for format-2 editing (ISO 12.3.7.4 GR14: "The DECIMAL-POINT IS
      *> COMMA clause has no effect on the editing or de-editing of a data item described with the locale format
      *> of the PICTURE clause"; its NOTE 3: the character WRITTEN for the decimal separator is always the
      *> period). This program is the byte-identity proof: under DPC the same edit produces the SAME bytes the
      *> non-DPC sibling (pb64t6_locale_edit_rules line 1) produces - the output separator is the LOCALE's, and
      *> the picture's '.' keeps its alignment role with no comma/period swap. The de-edit recovers the value
      *> (the literal 1234,50 is the DPC spelling of 1234.50).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T6DP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US"
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC +$ZZZZZZ9.99 LOCALE IS US SIZE IS 20.
       01 N PIC S9(7)V99 VALUE 1234,50.
       PROCEDURE DIVISION.
       MAIN.
           MOVE N TO A
           DISPLAY "[" A "]"
           MOVE ZERO TO N
           MOVE A TO N
           IF N = 1234,50
               DISPLAY "DPC OK"
           ELSE
               DISPLAY "DPC BAD " N
           END-IF
           STOP RUN.
*>--- test
*> id: pb490_simple_insertion_comma_mode
*> rules: [GR-12.3.7.4-14, GR-13.18.40.5-3, GR-13.18.40.5-6, GR-13.18.40.5-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB490 - the simple insertion SET is asked which character plays the GROUPING
      *> separator's part, never told. 13.18.40.2 SR13: "When the DECIMAL-POINT IS COMMA clause is
      *> specified, the symbol comma is the decimal separator and the symbol period is the grouping
      *> separator. The rules for the symbol period apply to the symbol comma, and the rules for the
      *> symbol comma apply to the symbol period." So under this clause the PERIOD is a simple
      *> insertion symbol (13.18.40.5 rule 3) and the COMMA is the decimal point, whose editing is
      *> SPECIAL insertion (rule 4) and which STOPS the suppression walk.
      *>
      *> G  ZZ.ZZZ,99 <- 12,34: the grouping period is embedded in the 'Z' string, so rule 7 a) gives
      *>    it the replacement character space along with every 'Z' left of the '1'; the comma is the
      *>    decimal point and is inserted => "    12,34".
      *> GS ZZ/ZZ <- 12: '/' is a simple insertion symbol in either mode => "   12".
      *> GF $$.$$9,99 <- 12,34: rule 6 a) lands the single currency occurrence immediately preceding
      *>    the first nonzero numeric character, the embedded grouping period being part of the
      *>    floating string => "   $12,34".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB490CMA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G        PIC ZZ.ZZZ,99.
       01 GS       PIC ZZ/ZZ.
       01 GF       PIC $$.$$9,99.
       PROCEDURE DIVISION.
           MOVE 12,34 TO G
           MOVE 12 TO GS
           MOVE 12,34 TO GF
           DISPLAY "G=[" G "] GS=[" GS "] GF=[" GF "]"
           GOBACK.
END PROGRAM PB490CMA.
