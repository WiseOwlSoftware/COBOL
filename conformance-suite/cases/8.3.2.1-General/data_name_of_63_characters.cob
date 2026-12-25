*>--- conformance-case
*> id: data_name_of_63_characters
*> rules: [SR-8.3.2.1-p1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:8.3.2.1: "A COBOL word is a character-string of not more than 63 characters". The data-name has 63: basic
*> letters, digits and hyphens. The control of data-name-of-64-characters.
*> Fails if a word with letters keeps the limit of the earlier editions, 31 characters.
IDENTIFICATION DIVISION.
PROGRAM-ID. WORDL63.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ABCDEFGHI1-ABCDEFGHI2-ABCDEFGHI3-ABCDEFGHI4-ABCDEFGHI5-ABCDEFGH PIC X VALUE "A".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK".
    STOP RUN.
