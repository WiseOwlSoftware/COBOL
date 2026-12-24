*>--- conformance-case
*> id: pb1402_extended_letters
*> rules: [GR-8.1.3.2-3, GR-8.1.3.2-4, SR-8.3.2.2-3, DOC-A.1-219, GR-8.1.3.2-1, 2002-GR-8.1.2.1-1,
*>    2002-GR-8.1.2.1-3, 2014-GR-8.1.2.1-1, 2014-GR-8.1.2-p2,
*>    2014-GR-8.1.2.1-4, 2014-GR-B.3.1-T1.1, 2014-GR-B.3.1-T1.3,
*>    2014-DOC-A.3-32, 2014-DOC-A.4.5-1, 2014-SR-B.1-p3,
*>    2014-DOC-A.1-201, 2014-GR-B.3.1-T1.52, 2014-GR-C.2-p1,
*>    2014-GR-8.1.2.1-3, 2014-SR-8.3.1.1.1-p7, 2014-GR-C.3-p1,
*>    2014-SR-8.3.1.1.1-p5, 2014-SR-8.3.1.1-p1]
*> accept: [2002, 2014]
*> requires: [2014-A.4.5]
*> source-format: free
*> portable: unverified
*>---
      *> NOT PORTABLE: an Annex C character is an extended letter only "if it exists in the
      *>   implementor-defined compile-time coded character set" (§2002:8.1.2.1 GR4a). The
      *>   basic-letter case rules are witnessed portably by pb1402_basic_letters_case_2002.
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
           STOP RUN.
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
