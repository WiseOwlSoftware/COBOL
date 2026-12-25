      *>--- conformance-case
      *> id: character_outside_the_latin_list_of_2014
      *> rules: [2014-GR-B.3.1-T1.1]
      *> flag: {kind: syntax, at: [2014],
      *>    why: "the word and its characters are in the source text"}
      *> control: annex_b_latin_letters_in_words_2014
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:8.1.2.1 GR4: "The set of extended letters consists of
      *> characters from the repertoire specified in Annex B", and
      *> the row Latin of §2014:B.3.1 lists those of its script by
      *> ranges. U+0234 (latin small letter l with curl) stands
      *> between the ranges 0222-0233 and 0250-02AD, in none of
      *> them.
      *> The text makes it an extended letter of 2014 in no
      *> implementation, so the word that holds it is illegal
      *> whatever the compile-time character set is. The control
      *> has every letter of the ranges, 0233 and 0250 among them.
      *> Fails if every Latin letter, or the list of a later
      *> edition, is taken for the row.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTLAT14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  XȴY PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
