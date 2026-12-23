*>--- conformance-case
*> id: picture-editing-lowercase-duplicate
*> rules: [SR-13.18.40.3-11]
*> source-format: free
*> portable: unverified
*>---
*> The two character-1 are one letter in two cases, so they are not distinct.
IDENTIFICATION DIVISION.
PROGRAM-ID. EDDUP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9T9 EDITING T IS ":" EDITING t IS "/".
PROCEDURE DIVISION.
    MOVE 12 TO A
    STOP RUN.
