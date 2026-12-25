*>--- conformance-case
*> id: picture-editing-lowercase-duplicate
*> rules: [SR-13.18.40.3-11]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: picture_editing_lowercase_character_1
*> source-format: free
*>---
*> The two character-1 are one letter in two cases, so they are not distinct: "no two instances of
*> character-1 shall be the same character" (§2023:13.18.40.3 SR11), and a lowercase letter is equivalent to its uppercase
*> letter (SR3). Fails if the two characters are compared as they are written.
IDENTIFICATION DIVISION.
PROGRAM-ID. EDDUP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9T9 EDITING T IS ":" EDITING t IS "/". *> <<
PROCEDURE DIVISION.
    MOVE 12 TO A
    STOP RUN.
