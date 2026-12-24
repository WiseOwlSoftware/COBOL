      *>--- conformance-case
      *> id: one_word_in_both_cases_cyrillic
      *> rules: [2002-GR-D.2.1-3]
      *> source-format: fixed
      *>---
      *> §2002:8.1.2.1 GR4c with Annex D: the capital letter U+0416
      *> is treated as the small letter U+0436. The two data-names
      *> are therefore one name, two level 01 entries have it, and
      *> a reference to it is not unique (§2002:8.4.1). Where the
      *> compile-time character set lacks a letter, the word is
      *> illegal for that. An implementation that has the letters
      *> and not the mapping accepts two items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FOLD3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XЖY PIC X VALUE "A".
       01  XжY PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY XЖY
           STOP RUN.
