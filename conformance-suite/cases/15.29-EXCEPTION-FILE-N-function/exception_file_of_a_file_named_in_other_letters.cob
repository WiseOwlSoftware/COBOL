*>--- conformance-case
*> id: exception_file_of_a_file_named_in_other_letters
*> rules: [RV-15.28.4-2, RV-15.29.4-2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:15.28.4 RV2 b) and §2023:15.29.4 RV2 b), argument-1 specified: the I-O status of the file connector, then "the
*> file-name exactly as specified in the SELECT clause", which is My-File here. The FD entry, the OPEN statement and
*> the argument spell the name in other letters. The OPEN succeeds: 00. The value is "as long as is needed": 9.
*> EXCEPTION-FILE-N is of class national and is compared with a national literal.
*> Fails if the name is that of the argument, of the FD entry or of the OPEN statement, or is in capitals.
IDENTIFICATION DIVISION.
PROGRAM-ID. XFLETTERS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT My-File ASSIGN TO "xfletter.dat".
DATA DIVISION.
FILE SECTION.
FD MY-FILE.
01 REC PIC X(5).
WORKING-STORAGE SECTION.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT my-file
    MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-FILE(MY-file)) TO E
    DISPLAY "[" FUNCTION EXCEPTION-FILE(MY-file) "] " E
    MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-FILE-N(MY-file)) TO E
    IF FUNCTION EXCEPTION-FILE-N(MY-file) = N"00My-File"
        DISPLAY "NATIONAL 00My-File " E
    ELSE
        DISPLAY "NATIONAL WRONG " E
    END-IF
    CLOSE my-file
    STOP RUN.
END PROGRAM XFLETTERS.
