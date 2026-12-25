      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_6-2
      *> rules: [2014-GR-B.3.1-T1.6]
      *> flag: {kind: syntax, at: [2014],
      *>    why: "the word and the place of the character in it are in the source text"}
      *> control: user_words_of_the_hebrew_combining_row
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:8.1.2.1 GR4b: "Characters identified as combining
      *> characters in Annex B shall not be written as the first or
      *> last character of a user-defined word." The row "Hebrew
      *> (combining):" of §2014:B.3.1 lists U+05B0, and the data-name has
      *> it as its first character. The control has the same character
      *> inside a word. Fails if the character is taken for a letter of
      *> the script.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31R6F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 ְAB PIC X VALUE "Y".
       PROCEDURE DIVISION.
           DISPLAY "ACCEPTED".
           STOP RUN.
