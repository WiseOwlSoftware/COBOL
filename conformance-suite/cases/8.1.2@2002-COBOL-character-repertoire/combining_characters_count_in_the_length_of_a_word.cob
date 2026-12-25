      *>--- conformance-case
      *> id: combining_characters_count_in_the_length_of_a_word
      *> rules: [2002-GR-8.1.2.1-4]
      *> flag: {kind: syntax, at: [2002], why: "the word
      *>    and its characters are in the source text"}
      *> control: suite14_word_of_31_with_combining_characters
      *> source-format: fixed
      *>---
      *> §2002:8.1.2.1 GR4d: "the base character and each
      *> combining character are treated as separate characters
      *> in determining the length of a user-defined word". The
      *> word holds 15 Hebrew letters alef, each with the point
      *> sheva, and two basic letters: 32 characters, over the
      *> limit of 31 (§2002:8.3.1.1). An implementation that
      *> counts a letter and its point as one finds 17 and
      *> accepts it. Where the compile-time character set lacks a
      *> character of the word, the word is illegal for that.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMBLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  אְאְאְאְאְאְאְאְאְאְאְאְאְאְאְXY PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
