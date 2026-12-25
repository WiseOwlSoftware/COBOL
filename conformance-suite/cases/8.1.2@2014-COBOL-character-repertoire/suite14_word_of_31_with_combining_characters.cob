*>--- conformance-case
*> id: suite14_word_of_31_with_combining_characters
*> rules: [2014-GR-8.1.2.1-4, 2002-GR-8.1.2.1-4]
*> accept: [2002, 2014]
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2014:8.1.2.1 GR4d, the control of suite14-word-of-32-with-combining-characters: 15 times alef with sheva and the letter X are 31
*> characters, the greatest length of a word (§2014:8.3.1.1). The program applies to an implementation that has extended letters
*> and these characters in its compile-time coded character set (§2014:8.1.2.1 GR4a).
*> Fails if the length is counted in bytes, or if a combining character is refused inside a word.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24W31.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 אְאְאְאְאְאְאְאְאְאְאְאְאְאְאְX PIC X(8).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "ACCEPTED"
    STOP RUN.
