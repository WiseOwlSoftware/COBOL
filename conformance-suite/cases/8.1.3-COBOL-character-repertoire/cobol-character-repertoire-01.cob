      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1965_annex_c_word_keys
      *> rules: [GR-8.1.3.2-3, GR-8.1.3.2-4]
      *> accept: [2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB1965 - a COBOL word is keyed by the ONE Annex C fold
      *> (ISO 8.1.3.2 GR3 and GR4 b)), never by the host's upper-casing.
      *> 1. The capital U with diaeresis U+00DC folds to U+00FC
      *>    (Annex C.2), so KÜP and KüP are one word, the EQUATE
      *>    synonym of UPPER-CASE (7.3.10.4 GR2). (The Kelvin sign,
      *>    which this case once folded to k, pairs with a BASIC
      *>    letter and is not folded, kb/Work PB4420.)
      *> 2. FINAL SIGMA and SIGMA are two words at 2023 (Annex E.2 item
      *>    14 deleted (03C2,03C3)): Xς and Xσ are two EXTERNAL items
      *>    and two methods. The host's upper-casing wrote both as
      *>    capital sigma: one shared item (MAIN S), and a C# class with
      *>    two members of one name (CS0111).
       >>COBOL-WORDS EQUATE "UPPER-CASE" WITH "KÜP"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1965M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1965CL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Xς PIC X EXTERNAL.
       01 W PIC X(3) VALUE "abc".
       01 O USAGE OBJECT REFERENCE PB1965CL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "SYNONYM " FUNCTION KüP (W).
           MOVE "F" TO Xς.
           CALL "PB1965S".
           DISPLAY "FINAL " Xς.
           INVOKE PB1965CL "NEW" RETURNING O.
           INVOKE O "Xς".
           INVOKE O "Xσ".
           STOP RUN.
       END PROGRAM PB1965M.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1965S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Xσ PIC X EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "S" TO Xσ.
           DISPLAY "SIGMA " Xσ.
           GOBACK.
       END PROGRAM PB1965S.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1965CL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. Xς.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "METHOD FINAL-SIGMA".
       END METHOD Xς.
       METHOD-ID. Xσ.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "METHOD SIGMA".
       END METHOD Xσ.
       END OBJECT.
       END CLASS PB1965CL.
      *>--- test
      *> id: pb4240-context-word-spelled-with-dotted-capital-i
      *> rules: [GR-8.1.3.2-3, GR-8.1.3.2-4]
      *> portable: unverified
      *>---
      *> kb/Work PB4240, review finding R2-1 - a context-sensitive word
      *> (8.10) is a keyword, matched on the basic letters alone (8.1.3.2
      *> 3) a); the Annex C fold of 4) governs user-defined words only,
      *> owner decision 2026-10-31). CLASSİFİCATİON, written with U+0130,
      *> is no CLASSIFICATION clause of the OBJECT-COMPUTER paragraph.
      *> The lexer leaves the word an IDENTIFIER, so the parser's text
      *> predicate (CobolWordsMap.Is) decides; it fails when that
      *> predicate compares by the fold, which reads the word as the
      *> clause and compiles the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4240C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X CLASSİFİCATİON IS USER-DEFAULT.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: pb4240-function-name-spelled-with-dotted-capital-i
      *> rules: [GR-8.1.3.2-3, GR-8.1.3.2-4]
      *> portable: unverified
      *>---
      *> kb/Work PB4240, review finding R2-1 - an intrinsic function
      *> name (8.11) is a word the standard defines, no user-defined
      *> word, so it is matched on the basic letters alone (8.1.3.2 3)
      *> a); the Annex C fold of 4) governs user-defined words only,
      *> owner decision 2026-10-31). FUNCTION İNTEGER, written with
      *> U+0130, names no intrinsic function. It fails when the
      *> function catalog is searched by the fold, which reads the
      *> word as INTEGER and compiles the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4240F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION İNTEGER(1.5) TO N.
           STOP RUN.
      *>--- test
      *> id: pb4240-keyword-spelled-with-dotted-capital-i
      *> rules: [GR-8.1.3.2-3, GR-8.1.3.2-4]
      *> portable: unverified
      *>---
      *> kb/Work PB4240 - ISO 8.1.3.2 3) a): "COBOL basic letters
      *> appearing elsewhere within the compilation group are treated in
      *> a case-insensitive manner", and 4) opens "Extended letters in
      *> user-defined words are subject to the following rules": the
      *> Annex C fold of an extended letter governs user-defined words
      *> only (owner decision 2026-10-31; U+0130, capital I with dot
      *> above, folds to no letter at all since kb/Work PB4420). So DİSPLAY
      *> is not the DISPLAY verb, and a user word in a statement's place
      *> is no statement: COBOL0001 at every edition with extended
      *> letters. It fails when a keyword is matched by the fold, which
      *> makes the line a DISPLAY statement that compiles and runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4240V.
       PROCEDURE DIVISION.
           DİSPLAY "HI".
           STOP RUN.
      *>--- test
      *> id: pb4420-class-condition-keyword-spelled-with-dotted-capital-i
      *> rules: [GR-8.1.3.2-3, GR-8.1.3.2-4]
      *> portable: unverified
      *>---
      *> kb/Work PB4420 - NUMERIC in a class condition is a keyword
      *> (8.8.4.4.2, cite.py --check: OK), matched on the basic letters
      *> alone (8.1.3.2 3) a)); NUMERİC, written with U+0130, is a user-
      *> defined word that names no alphabet-name or class-name:
      *> COBOL1639, and it is no reserved word either (it was COBOL0901
      *> as well while the fold mapped U+0130 to i). It fails when the
      *> class-condition arm compares the word through the fold.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4420N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XM PIC X(4) VALUE "1234".
       PROCEDURE DIVISION.
           IF XM IS NUMERİC DISPLAY 'Y' END-IF.
           STOP RUN.
      *>--- test
      *> id: pb4420-convert-format-word-spelled-with-dotted-capital-i
      *> rules: [GR-8.1.3.2-3, GR-8.1.3.2-4]
      *> portable: unverified
      *>---
      *> kb/Work PB4420 - the source-format and destination-format of
      *> FUNCTION CONVERT are keywords (15.19.2, cite.py --check: OK),
      *> matched on the basic letters alone (8.1.3.2 3) a)); the fold of
      *> 4) b) governs user-defined words only and applies no pair from
      *> U+0130 to i. NATİONAL is therefore no format keyword:
      *> COBOL1514. IntrinsicBinder.IsConvertFormatWord used to compare
      *> the word through the fold and accepted it as NATIONAL. The
      *> control is the same call written NATIONAL. It fails when that
      *> comparison folds U+0130.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4420C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XM PIC X(4) VALUE "ABCD".
       01 CVR PIC N(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONVERT(XM ANY NATİONAL HEX) TO CVR.
           DISPLAY CVR.
           STOP RUN.
      *>--- test
      *> id: pb4240-defined-spelled-with-dotted-capital-i
      *> rules: [GR-8.1.3.2-3, GR-8.1.3.2-4, GR-7.3.8.4.4-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4240 - the 7.3.8.4.4 defined condition's DEFINED is a
      *> keyword, matched on the basic letters alone (8.1.3.2 3) a); the
      *> Annex C fold of 4) governs user-defined words only, owner
      *> decision 2026-10-31). DEFİNED, written with U+0130, is not
      *> DEFINED, so the constant conditional expression after >>IF is
      *> malformed (COBOL1619). It fails when DEFINED is compared by the
      *> fold, which reads the condition as X IS DEFINED and compiles.
       >>DEFINE X 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4240D.
       PROCEDURE DIVISION.
       >>IF X DEFİNED
           DISPLAY "DEFINED".
       >>END-IF
           STOP RUN.
      *>--- test
      *> id: pb4240-directive-word-spelled-with-dotted-capital-i
      *> rules: [GR-8.1.3.2-3, GR-8.1.3.2-4, SR-7.3.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB4240 - a compiler-directive word (8.12) is a keyword,
      *> matched on the basic letters alone (8.1.3.2 3) a); the Annex C
      *> fold of 4) governs user-defined words only, owner decision
      *> 2026-10-31). >>İF, written with U+0130, heads no directive,
      *> so the line is not the IF directive. It fails when the
      *> directive word is read by the fold, which makes >>İF and
      *> >>END-İF the IF directive and compiles the program.
       >>DEFINE X 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4240I.
       PROCEDURE DIVISION.
       >>İF X DEFINED
           DISPLAY "DEFINED".
       >>END-İF
           STOP RUN.
      *>--- test
      *> id: pb1965-method-names-one-word-before-2023
      *> rules: [GR-8.1.3.2-4]
      *> portable: unverified
      *>---
      *> kb/Work PB1965 - before COBOL 2023 Annex C maps FINAL SIGMA
      *> U+03C2 to SIGMA U+03C3 (the mapping Annex E.2 item 14 deleted
      *> at 2023), so Xς and Xσ are ONE method-name and the class
      *> defines it twice. At 2023 they are two (the positive golden
      *> 2023/pb1965_annex_c_word_keys).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1965NC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. Xς.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "METHOD FINAL-SIGMA".
       END METHOD Xς.
       METHOD-ID. Xσ.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "METHOD SIGMA".
       END METHOD Xσ.
       END OBJECT.
       END CLASS PB1965NC.
      *>--- test
      *> id: pb3845-nbsp-word-unparseable
      *> rules: [GR-8.1.3.2-4]
      *> portable: unverified
      *>---
      *> kb/Work PB3845 - ISO 8.3.2.1 / 8.1.3.2 GR4 / Annex B: the line below holds a no-break space (U+00A0), which
      *> is no character of an Annex B word. The lexer reads it as a word (so the diagnostic can name the
      *> character), the grammar can place no word there, and the parse fails at the NEXT token: the screen of the
      *> word characters must name U+00A0 all the same, at every target. No edition's Annex B holds U+00A0, so it is
      *> no extended letter and COBOL-85 refuses it with the same COBOL2773, not the 2002 introduction gate (kb/Work
      *> PB4130); an Annex B letter at COBOL-85 is that gate (pb3845-extended-letter-unparseable-85).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB3845A.
000300 PROCEDURE DIVISION.
000400   
000500     STOP RUN.
      *>--- test
      *> id: pb4278-leading-hyphen-in-a-word
      *> rules: [GR-8.1.3.2-4]
      *> portable: unverified
      *>---
      *> kb/Work PB4278 - ISO 8.3.2.1: "The hyphen or underscore
      *> shall not appear as the first or last character in such
      *> words." -NAME is one character-string (ISO 8.3.1), and no
      *> arithmetic expression holds it (a DISPLAY operand is no
      *> expression), so it is a COBOL word that breaks the rule. The
      *> refusal names the rule and the word at every edition
      *> (COBOL2773), where it used to name only the parse error the
      *> minus split caused (COBOL5506).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4278L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NAME PIC X(5) VALUE "CREME".
       PROCEDURE DIVISION.
           DISPLAY -NAME.
           STOP RUN.
      *>--- test
      *> id: pb4278-trailing-hyphen-in-a-word
      *> rules: [GR-8.1.3.2-4]
      *> portable: unverified
      *>---
      *> kb/Work PB4278 - ISO 8.3.2.1: "The hyphen or underscore
      *> shall not appear as the first or last character in such
      *> words." ISO 8.3.1: "A character-string is delimited by
      *> separators", and the hyphen is no separator, so NAME- is one
      *> COBOL word that breaks the rule. The refusal names the rule
      *> and the word at every edition (COBOL2773), where it used to
      *> name only the parse error the minus split caused (COBOL1941).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4278T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NAME- PIC X(5) VALUE "CREME".
       PROCEDURE DIVISION.
           DISPLAY NAME-.
           STOP RUN.
