      *>--- conformance-case
      *> id: character_outside_annex_c_in_a_word
      *> rules: [2002-GR-8.1.2.1-4]
      *> flag: {kind: syntax, at: [2002], why: "the word
      *>    and its characters are in the source text"}
      *> control: word_of_basic_letters
      *> source-format: fixed
      *>---
      *> §2002:8.1.2.1 GR4: the extended letters are "characters
      *> from the repertoire specified in Annex C". The
      *> multiplication sign, U+00D7, is not in that annex, so no
      *> word may hold it (§2002:8.3.1.1), whatever the
      *> compile-time character set is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOTANNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X×Y PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
