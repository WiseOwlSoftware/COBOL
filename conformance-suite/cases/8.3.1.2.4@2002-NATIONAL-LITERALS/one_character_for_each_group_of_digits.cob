      *>--- conformance-case
      *> id: one_character_for_each_group_of_digits
      *> rules: [2002-GR-8.3.1.2.4.3-4, 2002-GR-8.5.1.3-2]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.4.3 GR4: each group of digits is one
      *> national character. A is legal only if a group has one,
      *> two or four digits (§2002:8.3.1.2.4.2 SR5). B has 648
      *> digits, that is 648, 324 or 162 characters, more than the
      *> 160 a literal may have (SR1). The program is illegal
      *> whatever the group is. With four digits, UTF-16, B is 81
      *> pairs of surrogates, and each half of a pair is a
      *> character position (§2002:8.5.1.3): an implementation that
      *> counts a pair as one finds 81 characters and accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEXPAIR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MARK PIC X VALUE "A".
       01  A PIC N(4) VALUE NX"0041".
       01  B PIC N(160) VALUE
           NX"D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00"-
           "D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00"-
           "D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00"-
           "D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00"-
           "D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00"-
           "D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00"-
           "D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00"-
           "D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00"-
           "D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00"-
           "D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00"-
           "D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00"-
           "D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00"-
           "D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00D83DDE00"-
           "D83DDE00D83DDE00D83DDE00".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY MARK
           STOP RUN.
