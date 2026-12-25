*>--- conformance-case
*> id: word-of-64-with-combining-characters
*> rules: [GR-8.1.3.2-4, SR-8.3.2.1-p1]
*> flag: {kind: syntax, at: {from: 2023}, why: "the word is in the source text, and more than 63 characters are no COBOL word"}
*> control: word_of_63_with_combining_characters
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2023:8.1.3.2 GR4c: "the base character and each combining character are treated as separate characters in determining the length
*> of a user-defined word", and a COBOL word is "a character-string of not more than 63 characters" (§2023:8.3.2.1).
*> The word holds 31 times the Hebrew letter alef, 05D0, with the point sheva, 05B0, and the two letters XY: 64 characters.
*> A compiler that counts a letter and its point as one finds 33 and accepts it. Where the compile-time character set lacks a
*> character of the word, the word is illegal for that.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24W64.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 אְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְאְXY PIC X(8).  *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "ACCEPTED"
    STOP RUN.
