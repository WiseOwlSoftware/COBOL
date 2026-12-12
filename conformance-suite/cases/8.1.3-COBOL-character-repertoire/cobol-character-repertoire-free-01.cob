*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1402_extended_letters_2023
*> rules: [GR-8.1.3.2-3, GR-8.1.3.2-4, DOC-A.1-20]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1402 - the COBOL 2023 Annex B and Annex C (ISO 8.1.3.2 GR4; 8.3.2.1). U+0131 and
      *> U+03C2 no longer fold (Annex E.2 item 14), so each names a word of its own; E.3.3 items 5 and 6
      *> add the capital sharp s, Adlam and the combining marks; E.3.3 item 4 lets the Kelvin sign start
      *> a word; U+30FB is medial only (E.2 item 4). The Kelvin sign pairs with the BASIC letter k, (212A,006B), which
      *> 8.1.3.2 4) b) does not reach (kb/Work PB4420): K-WERT is a word of its own, written with the Kelvin sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1402XM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ıTEM            PIC X    VALUE "D".
       01 ITEM            PIC X    VALUE "I".
       01 Xς              PIC X    VALUE "F".
       01 XΣ              PIC X    VALUE "S".
       01 GRÖẞE           PIC X(3) VALUE "BIG".
       01 𞤀𞤁            PIC X    VALUE "A".
       01 CAFÉ           PIC X    VALUE "C".
       01 K-WERT          PIC X    VALUE "K".
       01 A・B            PIC X    VALUE "M".
       PROCEDURE DIVISION.
       ANFANG.
           DISPLAY ıtem item.
           DISPLAY xς xσ.
           DISPLAY größe.
           DISPLAY 𞤢𞤣.
           DISPLAY café.
           DISPLAY K-wert.
           DISPLAY a・b.
           GOBACK.
       END PROGRAM PB1402XM.
*>--- test
*> id: pb4240-cobol-words-existing-word-spelled-with-dotted-capital-i
*> rules: [GR-8.1.3.2-3, GR-8.1.3.2-4, SR-7.3.10.3-3]
*> portable: unverified
*>---
*> kb/Work PB4240, review finding R2-1 - 7.3.10.3 SR3 (cite.py --check 7.3.10.3 "The content of literal-1, literal-3, and
*> literal-4 shall be a reserved word, a context-sensitive word, or an intrinsic function name" -> OK 3)): the existing
*> word is a keyword, matched on the basic letters alone (8.1.3.2 3) a); the Annex C fold of 4) governs user-defined words
*> only, owner decision 2026-10-31). DİSPLAY, written with U+0130, is no reserved word, so UNDEFINE names no word to
*> undefine. It fails when the literal is read by the fold, which makes it DISPLAY and accepts the directive.
       >>COBOL-WORDS UNDEFINE "DİSPLAY"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4240W.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1402_extended_letters
*> rules: [GR-8.1.3.2-3, GR-8.1.3.2-4, SR-8.3.2.2-3, DOC-A.1-219, GR-8.1.3.2-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1402 - extended letters in COBOL words (ISO 8.3.2.1; 8.1.3.2 GR4; Annex B; Annex A.4.6).
      *> COBOL 2002 introduced them: data-, condition-, paragraph- and program-names hold Annex B letters,
      *> and an uppercase letter folds to its Annex C lowercase (8.1.3.2 GR4 b), so CAFE-acute and cafe-acute
      *> are one word. Below 2023 Annex C also maps U+03C2 to U+03C3 (deleted at 2023 by Annex E.2 item 14),
      *> and U+30FB may end a word (made medial at 2023, E.2 item 4). It maps U+0131 to i as well, but a fold
      *> to a BASIC letter is no "corresponding lowercase extended letter" (8.1.3.2 4) b)) and is not applied
      *> at any edition (kb/Work PB4420): ıTEM-A and ITEM-A are two words.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1402XL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ZÄHLER          PIC 9(2) VALUE 0.
          88 ÜBER-FÜNF    VALUE 6 THRU 99.
       01 CAFÉ            PIC X(5) VALUE "CREME".
       01 ΠΟΣΌ            PIC 9(3) VALUE 42.
       01 ДАННЫЕ          PIC X(3) VALUE "ABC".
       01 ıTEM-A          PIC X    VALUE "Q".
       01 ITEM-A          PIC X    VALUE "R".
       01 WORTς           PIC X    VALUE "S".
       01 ABC・           PIC X(3) VALUE "MXA".
       PROCEDURE DIVISION.
       ANFANG.
           PERFORM SCHRITT-É 7 TIMES.
           IF über-fünf DISPLAY "ZAEHLER " zähler END-IF.
           DISPLAY café.
           DISPLAY ποσό.
           DISPLAY данные.
           DISPLAY ıtem-a.
           DISPLAY item-a.
           DISPLAY wortσ.
           DISPLAY abc・.
           CALL "prüfung" USING café.
           GOBACK.
       SCHRITT-É.
           ADD 1 TO Zähler.
       END PROGRAM PB1402XL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRÜFUNG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TEXT-É PIC X(5).
       PROCEDURE DIVISION USING text-é.
           DISPLAY "PRUEFUNG " TEXT-É.
           GOBACK.
       END PROGRAM PRÜFUNG.
*>--- test
*> id: pb1402-annex-b-2023-letter-before-2023
*> rules: [GR-8.1.3.2-4]
*> portable: unverified
*>---
      *> Annex E.3.3 item 5 (kb/Work PB1402): the Adlam letters joined Annex B at COBOL 2023, so before 2023
      *> U+1E900 is no character of a COBOL word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1402N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 𞤀𞤁 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY 𞤀𞤁.
           STOP RUN.
*>--- test
*> id: pb1402-not-an-annex-b-character
*> rules: [GR-8.1.3.2-4]
*> portable: unverified
*>---
      *> ISO 8.3.2.1 / Annex B (kb/Work PB1402): U+20AC EURO SIGN is no character of Annex B, so it cannot
      *> stand in a COBOL word; the lexer keeps it in the word and the Annex B screen names it at every
      *> target, COBOL-85 too (kb/Work PB4130: it is no extended letter, so the 2002 gate does not apply).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1402N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PREIS€ PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
           DISPLAY PREIS€.
           STOP RUN.
*>--- test
*> id: pb3845-extended-letter-unparseable-85
*> rules: [GR-8.1.3.2-4]
*> portable: unverified
*>---
      *> kb/Work PB3845 - ISO 8.3.2.1: the COBOL-85 word is basic letters, digits and hyphen, so an extended letter is the
      *> COBOL-2002 introduction gate. The statement below does not parse; the gate is asked of the word the lexer
      *> read, not of the tree, so it is named all the same.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3845B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CAFÉ PIC X(5) VALUE "CREME".
       PROCEDURE DIVISION.
           DISPLAY CAFÉ MOVE TO.
           STOP RUN.
*>--- test
*> id: pb3845-removed-character-unparseable-2023
*> rules: [GR-8.1.3.2-4]
*> portable: unverified
*>---
      *> kb/Work PB3845 - Annex B.3 item 3 / Annex E.2 item 4: from COBOL 2023 U+30FB KATAKANA MIDDLE DOT is permitted only
      *> inside a word, so it may no longer end one. The statement below does not parse; the removed-construct gate is
      *> asked of the word the lexer read, so it is named all the same.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3845D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ABC・ PIC X VALUE "M".
       PROCEDURE DIVISION.
           DISPLAY ABC・ MOVE TO.
           STOP RUN.
*>--- test
*> id: pb3845-underscore-unparseable-85
*> rules: [GR-8.1.3.2-4]
*> portable: unverified
*>---
      *> kb/Work PB3845 - ISO 8.3.2.1: "the basic special characters hyphen and underscore" - the underscore is a COBOL-2002
      *> introduction (the COBOL-85 set is hyphen-only). The statement below does not parse; the gate is asked of the
      *> word the lexer read, so it is named all the same.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3845C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MY_NAME PIC X(5) VALUE "CREME".
       PROCEDURE DIVISION.
           DISPLAY MY_NAME MOVE TO.
           STOP RUN.
*>--- test
*> id: pb4130-no-break-space-in-a-word
*> rules: [GR-8.1.3.2-4]
*> portable: unverified
*>---
      *> ISO 8.3.2.1 / Annex B (kb/Work PB4130): U+00A0 NO-BREAK SPACE is no character of any edition's Annex B, so
      *> it cannot stand in a COBOL word at ANY target. At COBOL-85 the refusal is the word-character rule
      *> (COBOL2773), not the extended-letter gate (COBOL0900): the character is not an extended letter, so
      *> "COBOL-2002 introduced extended letters" would blame the target for the character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4130N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PREIS  PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
           DISPLAY PREIS .
           STOP RUN.
*>--- test
*> id: pb4156-extended-letter-beside-euro-sign
*> rules: [GR-8.1.3.2-4]
*> portable: unverified
*>---
      *> ISO 8.3.2.1 / 8.1.3.2 GR4 / Annex B (kb/Work PB4156): the word CAFÉ€ holds TWO characters outside COBOL-85's
      *> word set. The É is an extended letter (Annex B holds it), which COBOL-85 lacks: the 2002 introduction gate
      *> (COBOL0900) names it. The euro sign is in no edition's Annex B, so it is no extended letter: the
      *> word-character rule (COBOL2773) names it at every target. The decision is per CHARACTER, so the euro sign
      *> does not hide the É from the gate at COBOL-85 (the gate was once skipped for the whole word).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4156N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CAFÉ€ PIC X(5) VALUE "hello".
       PROCEDURE DIVISION.
           DISPLAY CAFÉ€.
           STOP RUN.
*>--- test
*> id: pb4234-leading-underscore-in-a-word
*> rules: [GR-8.1.3.2-4]
*> portable: unverified
*>---
      *> kb/Work PB4234 - ISO 8.3.2.1: "The hyphen or underscore shall not appear as the first or last character in
      *> such words." _NAME is a COBOL word that breaks that rule, so the refusal names the rule and the word at every
      *> edition (COBOL-85 also lacks the underscore itself), instead of "unexpected '_'" beside a word it split.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4234L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 _NAME PIC X(5) VALUE "CREME".
       PROCEDURE DIVISION.
           DISPLAY _NAME.
           STOP RUN.
*>--- test
*> id: pb4234-trailing-underscore-in-a-word
*> rules: [GR-8.1.3.2-4]
*> portable: unverified
*>---
      *> kb/Work PB4234 - ISO 8.3.2.1: "The hyphen or underscore shall not appear as the first or last character in
      *> such words." NAME_ is a COBOL word that breaks that rule (the sibling of the leading underscore: the lexer
      *> used to end the word before the underscore, which then failed the parse on its own).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4234T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NAME_ PIC X(5) VALUE "CREME".
       PROCEDURE DIVISION.
           DISPLAY NAME_.
           STOP RUN.
