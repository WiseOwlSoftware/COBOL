*>--- conformance-case
*> id: character-behind-the-last-han-character
*> rules: [SR-B.1-p1, SR-B.3-1]
*> flag: {kind: syntax, at: {from: 2023}, why: "the word and its characters are in the source text"}
*> control: character-behind-the-last-han-character-control
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2023:B.1: the repertoire is the characters "that the Unicode Standard Annex, UAX #31, Unicode version 13.0.0, classifies
*> as Identifier Characters". A range of the row Han of §2023:B.3 ends at 9FFC; U+9FFD came with Unicode 14.0, so it is no
*> character of a word, though a later version classifies it as one.
*> Fails if the compiler asks the character tables of its platform, of a later version, and not the list of the annex.
IDENTIFICATION DIVISION.
PROGRAM-ID. M12HAN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C鿽 PIC X VALUE "A". *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "ACCEPTED"
    STOP RUN.
