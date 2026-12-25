      *>--- conformance-case
      *> id: character_outside_the_latin_list
      *> rules: [2002-GR-C.2.1-T1.1]
      *> flag: {kind: syntax, at: [2002],
      *>    why: "the word and its characters are in the source text"}
      *> control: annex_c_latin_letters_in_words
      *> source-format: fixed
      *>---
      *> §2002:8.1.2.1 GR4: the extended letters are "characters
      *> from the repertoire specified in Annex C", and the row
      *> Latin of §2002:C.2.1 lists those of its script by ranges.
      *> U+0218 (latin capital letter s with comma below) stands
      *> between the ranges 01FA-0217 and 0250-02A8, in none of
      *> them. The row of 2014 has it (01C4-021F).
      *> The text makes it an extended letter of 2002 in no
      *> implementation, so the word that holds it is illegal
      *> whatever the compile-time character set is. The control
      *> has every letter of the ranges, 0217 and 0250 among them.
      *> Fails if every Latin letter, or the list of a later
      *> edition, is taken for the row.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTLATN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  XȘY PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
