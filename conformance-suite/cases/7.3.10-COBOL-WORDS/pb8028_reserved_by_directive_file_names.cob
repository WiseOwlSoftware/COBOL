*>--- conformance-case
*> id: pb8028_reserved_by_directive_file_names
*> rules: [GR-7.3.10.4-5]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.10.4 GR5 bars literal-6 from the user-defined words alone. device-name-1 of the ASSIGN clause and
*> feature-name-1 of the RECORD DELIMITER clause (§2023:12.4.5) are system-names (§2023:8.3.2.3.1), so each reserved word
*> stands there; the record written is the record read.
>>COBOL-WORDS RESERVE "PB8028D"
>>COBOL-WORDS RESERVE "LINE-SEQUENTIAL"
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8028B.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO PB8028D
        RECORD DELIMITER IS LINE-SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 5 CHARACTERS.
01 FR PIC X(5).
PROCEDURE DIVISION.
    OPEN OUTPUT F
    MOVE "ABCDE" TO FR
    WRITE FR
    CLOSE F
    OPEN INPUT F
    MOVE SPACES TO FR
    READ F AT END DISPLAY "END" END-READ
    DISPLAY FR
    CLOSE F
    STOP RUN.
