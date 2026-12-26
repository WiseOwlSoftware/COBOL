*>--- conformance-case
*> id: picture-editing-first-and-third-character-same
*> rules: [SR-13.18.40.3-11]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: picture_editing_three_phrases
*> requires: [A.3-23]
*> source-format: free
*>---
*> §2023:13.18.40.3 SR11: "If more than one EDITING phrase is specified in one PICTURE clause, no two instances of
*> character-1 shall be the same character." The first and the third EDITING phrase name T, the second U.
*> Fails if each phrase is compared only with its neighbour, or only the first two are compared.
IDENTIFICATION DIVISION.
PROGRAM-ID. PICED3.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9T9U9T9 EDITING T IS ":" EDITING U IS "/" EDITING T IS "-". *> <<
PROCEDURE DIVISION.
MAIN-P.
    MOVE 1234 TO A
    DISPLAY A
    STOP RUN.
