      *>--- conformance-case
      *> id: one_word_in_both_cases_greek
      *> rules: [2002-GR-D.2.1-2, 2002-GR-8.1.2.1-4]
      *> source-format: fixed
      *>---
      *> §2002:8.1.2.1 GR4c with Annex D: the capital letter U+03A9
      *> is treated as the small letter U+03C9. The two data-names
      *> are therefore one name, two level 01 entries have it, and
      *> a reference to it is not unique (§2002:8.4.1). Where the
      *> compile-time character set lacks a letter, the word is
      *> illegal for that. An implementation that has the letters
      *> and not the mapping accepts two items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FOLD2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XΩY PIC X VALUE "A".
       01  XωY PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY XΩY
           STOP RUN.
