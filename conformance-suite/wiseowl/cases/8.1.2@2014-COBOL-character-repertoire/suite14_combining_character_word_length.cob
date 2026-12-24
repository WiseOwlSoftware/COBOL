      *>--- conformance-case
      *> id: suite14_combining_character_word_length
      *> rules: [2014-GR-8.1.2.1-4]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.1.2.1 GR4 d: "the base character and each combining
      *> character are treated as separate characters in determining
      *> the length of a user-defined word."
      *> The data-name has 28 letters A, the letter U+0915, the
      *> combining character U+093E and a letter B: 31 characters, the
      *> most a user-defined word has. Extended letters are an optional
      *> feature (§2014:8.1.2.1 NOTE), so this test is of WiseOwl
      *> alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W271A643.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AAAAAAAAAAAAAAAAAAAAAAAAAAAAकाB PIC X VALUE "k".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY AAAAAAAAAAAAAAAAAAAAAAAAAAAAकाB
           STOP RUN.
