      *>--- conformance-case
      *> id: 2014-GR-B_3_2-p1-2
      *> rules: [2014-GR-B.3.2-p1]
      *> flag: {kind: syntax, at: [2014],
      *>    why: "the word and the place of the character in it are in the source text"}
      *> control: suite14_middle_dot_in_a_word
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:8.1.2.1 GR4b forbids the characters "identified as
      *> special characters in Annex B" as the first or last character
      *> of a user-defined word. §2014:B.3.2 lists 00B7, the middle
      *> dot, under "Special characters:", and the data-name has it as
      *> its first character. The control has it inside a word. Fails
      *> if the middle dot is taken for an ordinary extended letter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MDLFIRST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 ·CD PIC X VALUE "Y".
       PROCEDURE DIVISION.
           DISPLAY "ACCEPTED".
           STOP RUN.
