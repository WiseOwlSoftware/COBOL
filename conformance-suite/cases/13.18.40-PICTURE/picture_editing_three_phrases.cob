*>--- conformance-case
*> id: picture_editing_three_phrases
*> rules: [SR-13.18.40.3-11]
*> accept: {from: 2023}
*> requires: [A.3-23]
*> source-format: free
*>---
*> The control of picture-editing-first-and-third-character-same: three EDITING phrases with three
*> characters. Each is a fixed editing sign control symbol, whose literal stands at its position in the edited item
*> (§2023:13.18.40.3 SR12), so 1234 is edited to 1:2/3-4.
IDENTIFICATION DIVISION.
PROGRAM-ID. PICED3C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9T9U9W9 EDITING T IS ":" EDITING U IS "/" EDITING W IS "-".
PROCEDURE DIVISION.
MAIN-P.
    MOVE 1234 TO A
    DISPLAY A
    STOP RUN.
