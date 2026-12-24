*>--- conformance-case
*> id: suite23_status_62_delete_file
*> rules: [GR-9.1.13.9-2]
*> accept: {from: 2023}
*> requires: [A.3-31, A.4.7]
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.1.13.9: "I-O status = 62. A file sharing conflict condition exists because a DELETE FILE statement
*> is attempted on a physical file and that physical file is currently open by another file connector."
*> FA and FB are two connectors of one physical file. DELETE FILE FB is attempted while FA has it open, sharing
*> with all other: 62, and FA still reads the record. After the CLOSE of FA the DELETE FILE is successful, and
*> the OPEN INPUT of the optional FB then finds no file (05).
*> Fails if the file is deleted while another connector has it open, or if another status is set.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ST62.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FA ASSIGN TO "S23ST62.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST-A
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL.
    SELECT OPTIONAL FB ASSIGN TO "S23ST62.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST-B
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL.
DATA DIVISION.
FILE SECTION.
FD FA.
01 A-REC PIC X(3).
FD FB.
01 B-REC PIC X(3).
WORKING-STORAGE SECTION.
01 ST-A PIC XX VALUE "??".
01 ST-B PIC XX VALUE "??".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT FA
    MOVE "ONE" TO A-REC
    WRITE A-REC
    CLOSE FA
    OPEN INPUT FA
    DELETE FILE FB
    DISPLAY "DELETE FILE " ST-B
    READ FA AT END DISPLAY "NO RECORD" END-READ
    DISPLAY "READ " A-REC " " ST-A
    CLOSE FA
    DELETE FILE FB
    DISPLAY "DELETE FILE " ST-B
    OPEN INPUT FB
    DISPLAY "OPEN INPUT " ST-B
    CLOSE FB
    STOP RUN.
