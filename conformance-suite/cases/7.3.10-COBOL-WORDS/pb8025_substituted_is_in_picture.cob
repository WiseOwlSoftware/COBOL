*>--- conformance-case
*> id: pb8025_substituted_is_in_picture
*> rules: [GR-7.3.10.4-4]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:7.3.10.4 GR4: the content of literal-5 "shall be used in
*> any syntax where the COBOL word that is the content of
*> literal-4 is documented as required or optional", so ES is the
*> optional word of the PICTURE clause (§2023:13.18.40.2), and IS
*> "may then be used as a user-defined word".
*> Fails if ES is refused there or taken as the character-string,
*> or if IS is no data-name.
>>COBOL-WORDS SUBSTITUTE "IS" BY "ES"
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8025B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC ES Z,ZZ9.99.
01 IS PIC X VALUE "3".
01 B PIC X.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 1234.5 TO A
    MOVE IS TO B
    DISPLAY A B
    STOP RUN.
