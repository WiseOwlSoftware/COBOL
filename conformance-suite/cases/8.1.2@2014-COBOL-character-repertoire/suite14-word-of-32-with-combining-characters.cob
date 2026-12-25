*>--- conformance-case
*> id: suite14-word-of-32-with-combining-characters
*> rules: [2014-GR-8.1.2.1-4]
*> flag: {kind: syntax, at: [2014], why: "the word is in the source text, and more than 31 characters are no COBOL word"}
*> control: suite14_word_of_31_with_combining_characters
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2014:8.1.2.1 GR4d: "the base character and each combining character are treated as separate characters in determining the length
*> of a user-defined word", and a COBOL word is "a character-string of not more than 31 characters" (§2014:8.3.1.1).
*> The word holds 15 times the Hebrew letter alef, 05D0, with the point sheva, 05B0, and the two letters XY: 32 characters.
*> A compiler that counts a letter and its point as one finds 17 and accepts it. Where the compile-time character set lacks a
*> character of the word, the word is illegal for that.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24W32.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 אְאְאְאְאְאְאְאְאְאְאְאְאְאְאְXY PIC X(8).  *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "ACCEPTED"
    STOP RUN.
