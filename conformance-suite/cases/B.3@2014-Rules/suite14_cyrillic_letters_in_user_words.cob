      *>--- conformance-case
      *> id: suite14_cyrillic_letters_in_user_words
      *> rules: [GR-8.1.3.2-4, 2014-GR-8.1.2.1-4, 2014-GR-B.3.1-T1.3,
      *>    2014-SR-8.3.1.1-p1, 2002-SR-8.3.1.1-p1]
      *> accept: {from: 2002}
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:8.1.2.1 GR4: "The set of extended letters consists of
      *> characters from the repertoire specified in Annex B,
      *> Characters permitted in user-defined words, excluding any
      *> character that is defined as a basic letter, basic digit, or
      *> basic special character in the COBOL character repertoire."
      *> The Cyrillic row of the table (§2014:B.3.1) holds 0400-0481.
      *> The two data-names are formed of its letters and a hyphen.
      *> The first is declared in capitals and referenced in small
      *> letters: "An uppercase extended letter is treated as though
      *> it were folded to its corresponding lowercase extended
      *> letter, if any" (GR4 c). The program applies to an
      *> implementation that supports extended letters and has these
      *> in its compile-time coded character set (GR4 a).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CYRIL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ДАННЫЕ PIC X(5) VALUE "FIRST".
       01 дом-Ж1 PIC X(6) VALUE "SECOND".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY данные
           DISPLAY дом-Ж1
           MOVE "THIRD" TO Данные
           DISPLAY ДАННЫЕ
           STOP RUN.
