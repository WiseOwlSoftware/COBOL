*>--- conformance-case
*> id: picture_editing_lowercase_character_1
*> rules: [SR-13.18.40.3-10, SR-13.18.40.3-11]
*> accept: {from: 2023}
*> source-format: free
*>---
*> A lowercase letter is equivalent to its uppercase letter in character-string-1, so t in the EDITING phrase and T
*> in the string are one character-1. The control of picture-editing-lowercase-duplicate.
IDENTIFICATION DIVISION.
PROGRAM-ID. EDLOW.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9T9 EDITING t IS ":".
01 B PIC 9t9 EDITING T IS ":".
PROCEDURE DIVISION.
    MOVE 12 TO A B DISPLAY A " " B
    STOP RUN.
