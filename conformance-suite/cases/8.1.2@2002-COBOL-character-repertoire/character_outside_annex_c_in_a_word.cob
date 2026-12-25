      *>--- conformance-case
      *> id: character_outside_annex_c_in_a_word
      *> rules: [2002-GR-8.1.2.1-4, 2014-GR-8.1.2.1-4, SR-B.3-1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the word
      *>    and its characters are in the source text"}
      *> control: word_of_basic_letters
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2002:8.1.2.1 GR4: the extended letters are "characters
      *> from the repertoire specified in Annex C"; §2014:8.1.2.1
      *> GR4 names Annex B, and §2023:B.3 SR1 opens its list
      *> with "The following characters are permitted in a
      *> user-defined word". The multiplication sign, U+00D7, is in
      *> none of the three: the Latin letters have a gap there,
      *> 00C0-00D6 and 00D8-00F6. So no word may hold it, whatever
      *> the compile-time character set is. Fails if the range runs
      *> on from 00C0 to 00F6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOTANNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X×Y PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
