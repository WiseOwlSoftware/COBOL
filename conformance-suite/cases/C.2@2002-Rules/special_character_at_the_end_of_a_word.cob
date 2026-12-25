      *>--- conformance-case
      *> id: special_character_at_the_end_of_a_word
      *> rules: [2002-GR-C.2.1-T1.26, 2002-GR-8.1.2.1-4]
      *> flag: {kind: syntax, at: [2002], why: "the word
      *>    and its characters are in the source text"}
      *> control: suite14_special_character_inside_a_word
      *> source-format: fixed
      *>---
      *> §2002:C.2.1 lists U+00B5, the micro sign, as a special
      *> character. If the compile-time character set has it, it
      *> shall not be the last character of a word (§2002:8.1.2.1
      *> GR4b); if the set has not, no word may hold it
      *> (§2002:8.3.1.1). So the data-name is illegal in every
      *> implementation; one that takes the character for an
      *> ordinary letter accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPCEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  Xµ PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY Xµ
           STOP RUN.
