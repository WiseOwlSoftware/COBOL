*>--- conformance-case
*> id: pb8025-substituted-is-stands-in-picture-as-the-string
*> rules: [GR-7.3.10.4-4]
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.10.4 GR4: once ES is substituted for IS, "the content of literal-4 shall no longer be a reserved word",
*> so the word after PIC is the character-string (§2023:13.18.40.2), and IS holds no picture symbol S may follow:
*> refused. The control is pb8025_substituted_is_in_picture.
>>COBOL-WORDS SUBSTITUTE "IS" BY "ES"
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8025C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC IS X.
PROCEDURE DIVISION.
    STOP RUN.
