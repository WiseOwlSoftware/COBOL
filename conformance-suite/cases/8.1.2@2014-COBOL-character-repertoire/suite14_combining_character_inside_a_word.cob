*>--- conformance-case
*> id: suite14_combining_character_inside_a_word
*> rules: [2014-GR-8.1.2.1-4, 2002-GR-8.1.2.1-4]
*> accept: [2002, 2014]
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2014:8.1.2.1 GR4b bars a combining character from the first and the last place of a word. Here the Hebrew point sheva, 05B0, stands
*> between two letters, which is legal: the control of suite14-combining-character-first-in-a-word and -last-in-a-word.
*> The program applies to an implementation that has extended letters and this character (§2014:8.1.2.1 GR4a).
IDENTIFICATION DIVISION.
PROGRAM-ID. S24CMBI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XְX PIC X(8).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "ACCEPTED"
    STOP RUN.
