*>--- conformance-case
*> id: suite23_status_41_open_and_delete_file
*> rules: [GR-9.1.13.7-1]
*> accept: {from: 2023}
*> requires: [A.3-31, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.1.13.7: "I-O status = 41. An OPEN statement or a DELETE FILE statement that is attempted for a file
*> connector in an open mode."
*> F is open when the second OPEN and the DELETE FILE are executed. Both are unsuccessful, both leave F open:
*> the record is written after them and read again. The status is a fatal one, so the USE procedure resumes at
*> the next statement (§2023:14.9.33). After the CLOSE the DELETE FILE is successful.
*> Fails if one of the two statements is successful, sets another status, or closes or deletes the file.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ST41.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23ST41.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(3).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
PROCEDURE DIVISION.
DECLARATIVES.
USE-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
USE-P.
    DISPLAY "USE " ST
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT F
    DISPLAY "OPEN " ST
    OPEN OUTPUT F
    DISPLAY "SECOND OPEN " ST
    DELETE FILE F
    DISPLAY "DELETE FILE " ST
    MOVE "ONE" TO F-REC
    WRITE F-REC
    DISPLAY "WRITE " ST
    CLOSE F
    OPEN INPUT F
    READ F AT END DISPLAY "NO RECORD" END-READ
    DISPLAY "READ " F-REC
    CLOSE F
    DELETE FILE F
    DISPLAY "DELETE FILE " ST
    STOP RUN.
