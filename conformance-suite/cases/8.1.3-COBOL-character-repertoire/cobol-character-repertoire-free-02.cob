*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4234-underscore-inside-a-word
*> rules: [GR-8.1.3.2-4]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4234 - ISO 8.3.2.1: "Each character of a COBOL word ... shall be selected from the set of basic
      *> letters, basic digits, extended letters, and the basic special characters hyphen and underscore. The hyphen or
      *> underscore shall not appear as the first or last character in such words." The underscore is a COBOL-2002
      *> introduction (the COBOL-85 set is hyphen-only). Inside a word, after a letter and before a letter or a
      *> digit, it is legal; the refused spellings (_NAME, NAME_) are the sibling negatives.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4234P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MY_NAME PIC X(5) VALUE "CREME".
       01 A1_2-B PIC 9(2) VALUE 42.
       PROCEDURE DIVISION.
           DISPLAY MY_NAME " " A1_2-B.
           GOBACK.
END PROGRAM PB4234P.
*>--- test
*> id: pb5702-annex-c-special-character-inside-a-word
*> rules: [GR-8.1.3.2-4]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB5702 - §2002:8.1.2.1 GR4b bars the special characters of Annex C (U+00B5 MICRO SIGN, and U+00B7
      *> MIDDLE DOT, which C.2.2 adds) only from the first and last place of a user-defined word; inside a word, between
      *> basic letters, each is permitted. The sibling negative ends a word on U+00B5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5702P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Xµy PIC X(3) VALUE "ONE".
       01 L·L PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
           DISPLAY Xµy " " L·L.
           GOBACK.
END PROGRAM PB5702P.
*>--- test
*> id: pb5702-annex-c-special-character-last-in-a-word-2002
*> rules: [GR-8.1.3.2-4]
*> portable: unverified
*>---
      *> kb/Work PB5702 - §2002:8.1.2.1 GR4b: "Characters identified as special characters in Annex C shall not be
      *> written as the first or last character of a user-defined word." U+00B5 MICRO SIGN is a special character of
      *> the 2002 Annex C (C.2.1), so at COBOL 2002 a word may not end on it. From 2023 Annex B permits it anywhere.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5702N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Xµ PIC X(3) VALUE "OK".
       PROCEDURE DIVISION.
           DISPLAY Xµ.
           STOP RUN.
*>--- test
*> id: pb5702-annex-d-roman-numeral-is-folded-2014
*> rules: [GR-8.1.3.2-4]
*> portable: unverified
*>---
      *> kb/Work PB5702 - §2002:8.1.2.1 GR4c: "An uppercase extended letter is treated as though it were folded to its
      *> corresponding lowercase extended letter in accordance with the case mapping described in Annex D, if any." 2002
      *> Annex D (D.2.1, D.2.2) lists no mapping for U+2160 ROMAN NUMERAL ONE, so at COBOL 2002 X<U+2160>Y and X<U+2170>Y
      *> are two names and the program has two items. 2014 and 2023 fold U+2160 to U+2170: one name, two declarations of it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5702S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XⅠY PIC X(2) VALUE "UP".
       01 XⅰY PIC X(2) VALUE "LO".
       PROCEDURE DIVISION.
           DISPLAY XⅠY " " XⅰY.
           STOP RUN.
*>--- test
*> id: pb5702-annex-d-roman-numeral-is-not-folded-2002
*> rules: [GR-8.1.3.2-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB5702 - §2002:8.1.2.1 GR4c: "An uppercase extended letter is treated as though it were folded to its
      *> corresponding lowercase extended letter in accordance with the case mapping described in Annex D, if any." 2002
      *> Annex D (D.2.1, D.2.2) lists no mapping for U+2160 ROMAN NUMERAL ONE, so at COBOL 2002 X<U+2160>Y and X<U+2170>Y
      *> are two names and the program has two items. 2014 and 2023 fold U+2160 to U+2170: one name, two declarations of it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5702R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XⅠY PIC X(2) VALUE "UP".
       01 XⅰY PIC X(2) VALUE "LO".
       PROCEDURE DIVISION.
           DISPLAY XⅠY " " XⅰY.
           GOBACK.
END PROGRAM PB5702R.
*>--- test
*> id: pb6175-word-outside-annex-c-cites-2002
*> rules: [GR-8.1.3.2-4]
*> portable: unverified
*>---
      *> kb/Work PB6175 - at COBOL 2002 a user-defined word is made of "basic letters, basic digits, extended letters, and
      *> the basic special characters hyphen and underscore" (§2002:8.3.1.1), and "The set of extended letters consists of
      *> characters from the repertoire specified in Annex C" (§2002:8.1.2.1 GR4). U+1E900 ADLAM CAPITAL LETTER ALIF is in
      *> no 2002 Annex C row (Adlam came with Unicode 9.0; COBOL 2023's Annex B.3 adds it), so the word is refused, and the
      *> message names the 2002 rule and Annex C, not the 2023 rule and Annex B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6175W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A𞤀B PIC X(3) VALUE "OK".
       PROCEDURE DIVISION.
           DISPLAY A𞤀B.
           STOP RUN.
*>--- test
*> id: pb6221-annex-b-special-character-first-in-a-word-2014
*> rules: [GR-8.1.3.2-4]
*> portable: unverified
*>---
      *> kb/Work PB6221 - §2014:8.1.2.1 GR4b: "Characters identified as special characters in Annex B shall not be
      *> written as the first or last character of a user-defined word." U+00B5 MICRO SIGN is a special character of
      *> the 2014 Annex B (B.3.1), so at COBOL 2014 a word may not begin with it. Sibling of the last-place negative.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6221F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 µX PIC X(3) VALUE "OK".
       PROCEDURE DIVISION.
           DISPLAY µX.
           STOP RUN.
*>--- test
*> id: pb6221-annex-b-special-character-last-in-a-word-2014
*> rules: [GR-8.1.3.2-4]
*> portable: unverified
*>---
      *> kb/Work PB6221 - §2014:8.1.2.1 GR4b: "Characters identified as special characters in Annex B shall not be
      *> written as the first or last character of a user-defined word." U+00B5 MICRO SIGN is a special character of
      *> the 2014 Annex B (B.3.1), so at COBOL 2014 a word may not end on it. From 2023 Annex B permits it anywhere.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6221L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Xµ PIC X(3) VALUE "OK".
       PROCEDURE DIVISION.
           DISPLAY Xµ.
           STOP RUN.
