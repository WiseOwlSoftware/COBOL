*>--- conformance-case
*> id: word_of_63_with_combining_characters
*> rules: [GR-8.1.3.2-4, SR-8.3.2.1-p1]
*> accept: {from: 2023}
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2023:8.1.3.2 GR4c, the control of word-of-64-with-combining-characters: 31 times alef with sheva and the letter X are 63
*> characters, the greatest length of a word (§2023:8.3.2.1). The program applies to an implementation that has extended letters
*> and these characters in its compile-time coded character set (§2023:8.1.3.2 GR4a).
*> Fails if the length is counted in bytes, or if a combining character is refused inside a word.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24W63.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 אְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְX PIC X(8).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "ACCEPTED"
    STOP RUN.
