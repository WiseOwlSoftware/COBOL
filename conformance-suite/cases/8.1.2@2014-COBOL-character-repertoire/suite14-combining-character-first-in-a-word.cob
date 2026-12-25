*>--- conformance-case
*> id: suite14-combining-character-first-in-a-word
*> rules: [2014-GR-8.1.2.1-4]
*> flag: {kind: syntax, at: [2014], why: "the word and the place of the character in it are in the source text"}
*> control: suite14_combining_character_inside_a_word
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2014:8.1.2.1 GR4b: "Characters identified as combining characters in Annex B shall not be written as the first or last character
*> of a user-defined word." The Hebrew point sheva, 05B0, is one (§2014:B.3.1), and the data-name has it as its first character.
*> Where the compile-time character set lacks it, no word may hold it, so the data-name is illegal in every implementation.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24CMBF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ְX PIC X(8).  *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "ACCEPTED"
    STOP RUN.
