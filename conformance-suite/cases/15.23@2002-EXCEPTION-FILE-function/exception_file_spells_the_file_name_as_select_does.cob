*>--- conformance-case
*> id: exception_file_spells_the_file_name_as_select_does
*> rules: [2002-RV-15.23.2-1, 2002-RV-15.24.2-1]
*> accept: [2002]
*> source-format: free
*>---
*> §2002:15.23.2 RV1 and §2002:15.24.2 RV1: a) two zeros where the last
*> exception status is no EC-I-O condition; b) else the I-O status, and then
*> "the file-name exactly as specified in the SELECT clause", in capitals and
*> small letters here. The FD entry, the OPEN and the READ statement spell the
*> name in other ways, and the ASSIGN clause has another name. The value "is
*> as long as is needed".
*> The READ statement is at end: I-O status 10. EXCEPTION-FILE-N is of class
*> national, so it is compared with a national literal and its length asked.
*> Fails if the name is written in capitals, as the READ statement spells it
*> or as the ASSIGN clause does, or is padded.
>>TURN EC-I-O CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. EXCNAME.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT My-File ASSIGN TO "excname.dat".
DATA DIVISION.
FILE SECTION.
FD MY-FILE.
01 REC PIC X(5).
WORKING-STORAGE SECTION.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM SHOW-LAST
    OPEN OUTPUT My-File
    CLOSE My-File
    OPEN INPUT MY-file
    READ my-file AT END DISPLAY "AT END" END-READ
    PERFORM SHOW-LAST
    CLOSE my-file
    STOP RUN.
SHOW-LAST.
    DISPLAY "[" FUNCTION EXCEPTION-FILE "]"
    MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-FILE-N) TO E
    IF FUNCTION EXCEPTION-FILE-N = N"00" DISPLAY "NATIONAL 00 " E
    ELSE
        IF FUNCTION EXCEPTION-FILE-N = N"10My-File"
            DISPLAY "NATIONAL 10My-File " E
        ELSE DISPLAY "NATIONAL WRONG " E END-IF
    END-IF.
