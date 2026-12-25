      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_50-2
      *> rules: [2014-GR-B.3.1-T1.50]
      *> flag: {kind: syntax, at: [2014],
      *>    why: "the word and the place of the character in it are in the source text"}
      *> control: 2014-GR-B_3_1-T1_50
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:8.1.2.1 GR4b: "Characters identified as combining
      *> characters in Annex B shall not be written as the first or
      *> last character of a user-defined word." The row "Mongolian:
      *> (combining)" of §2014:B.3.1 lists U+18A9, and the data-name
      *> has it as its first character. The control has the same
      *> character inside a word. Fails if the character is taken for a
      *> letter of the script.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R50F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 ᢩB PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "ACCEPTED".
           STOP RUN.
