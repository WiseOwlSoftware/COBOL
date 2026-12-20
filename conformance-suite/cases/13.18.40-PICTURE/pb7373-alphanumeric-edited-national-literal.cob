*>--- conformance-case
*> id: pb7373-alphanumeric-edited-national-literal
*> rules: [SR-13.18.40.3-9]
*> source-format: free
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.40.3 SR9, second half of its first sentence: "Otherwise, literal1, literal-2,
*> and literal-3 shall be alphanumeric literals." The subject has no USAGE NATIONAL and
*> character-string-1 holds no 'N', so the national literal N":" is refused - COBOL1955 alone.
*> Character-1 is written bare, as the general format prints it (13.18.40.2 Format 1, SR8), so
*> COBOL2149 is not drawn beside it. This is the spelling COBOL1955's description shows
*> (kb/Work PB7373); the national half is conformance:cases/13.18.40-PICTURE/pb492-national-edited-literal-class.
*> refuse-at names 2023 only: the PICTURE EDITING phrase is a COBOL-2023 introduction (COBOL0900 below it).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7373AN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CLOCK-TIME PIC XXTXX EDITING T IS N":".
PROCEDURE DIVISION.
MAIN.
    MOVE "0930" TO CLOCK-TIME
    STOP RUN.
