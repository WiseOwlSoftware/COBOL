*>--- conformance-case
*> id: data-name-of-64-characters
*> rules: [SR-8.3.2.1-p1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: data_name_of_63_characters
*> source-format: free
*>---
*> §2023:8.3.2.1: "A COBOL word is a character-string of not more than 63 characters". The marked entry has a data-name
*> of 64: basic letters, digits and hyphens.
*> Fails if only the length of names of digits is measured, or if a data-name has no limit.
IDENTIFICATION DIVISION.
PROGRAM-ID. WORDL64.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ABCDEFGHI1-ABCDEFGHI2-ABCDEFGHI3-ABCDEFGHI4-ABCDEFGHI5-ABCDEFGHI PIC X VALUE "A".  *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK".
    STOP RUN.
