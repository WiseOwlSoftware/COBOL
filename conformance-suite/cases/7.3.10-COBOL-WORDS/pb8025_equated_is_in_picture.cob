*>--- conformance-case
*> id: pb8025_equated_is_in_picture
*> rules: [GR-7.3.10.4-2]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.10.4 GR2: the synonym "may be used in any syntax requiring the use of the reserved word,
*> context-sensitive word, or intrinsic function name that is the content of literal-1". IS is written in the PICTURE
*> clause (§2023:13.18.40.2), so PIC ES X(3) is PIC IS X(3), with a comma and a space after ES too, and IS itself is
*> still the word.
>>COBOL-WORDS EQUATE "IS" WITH "ES"
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8025A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC ES X(3) VALUE ES "abc".
01 B PICTURE IS 9(2) VALUE 7.
01 C PIC es, Z9 VALUE IS " 5".
PROCEDURE DIVISION.
    DISPLAY A B C
    STOP RUN.
