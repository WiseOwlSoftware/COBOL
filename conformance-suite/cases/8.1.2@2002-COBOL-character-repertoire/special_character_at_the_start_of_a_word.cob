      *>--- conformance-case
      *> id: special_character_at_the_start_of_a_word
      *> rules: [2002-GR-8.1.2.1-4]
      *> flag: {kind: syntax, at: [2002], why: "the word
      *>    and its characters are in the source text"}
      *> control: suite14_special_character_inside_a_word
      *> source-format: fixed
      *>---
      *> §2002:8.1.2.1 GR4b: a special character of Annex C
      *> "shall not be written as the first or last character of
      *> a user-defined word". The micro sign, U+00B5, is one
      *> (§2002:C.2.1). If the compile-time character set lacks
      *> it, no word may hold it (§2002:8.3.1.1), so the
      *> data-name is illegal in every implementation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPCBEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  µX PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
