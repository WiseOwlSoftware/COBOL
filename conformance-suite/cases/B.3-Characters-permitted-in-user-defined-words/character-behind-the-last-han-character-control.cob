*>--- conformance-case
*> id: character-behind-the-last-han-character-control
*> rules: [SR-B.1-p1, SR-B.3-1]
*> accept: {from: 2023}
*> requires: [A.4.6]
*> source-format: free
*>---
*> The control of character-behind-the-last-han-character: the word has U+9FFC, the last character of the range.
IDENTIFICATION DIVISION.
PROGRAM-ID. M12HANK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C鿼 PIC X VALUE "A".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "ACCEPTED"
    STOP RUN.
