*>--- conformance-case
*> id: suite23_status_09_not_for_allowed_characters
*> rules: [GR-9.1.13.2-7]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.1.13.2: "I-O status = 09. A READ statement for a line sequential file has successfully executed but the
*> record contains one or more characters that are not in the implementor-defined character set for a line
*> sequential file."
*> The character set is the implementor's, and the same set decides whether a WRITE of the character is
*> successful (§2023:9.1.13.10, status 71). So a record that a WRITE accepted with 00 holds no character outside
*> the set, and its READ sets 00, not 09. The program shows it for letters, digits and a space, and for the
*> character X"01", which an implementation may refuse: 71 at the WRITE, a fatal status, is taken by the USE
*> procedure, which ends the run unit with the same line.
*> Fails if 09 is set for a record whose characters are in the set, or if the READ is not successful.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ST09.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23ST09.DAT" ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS ST.
    SELECT G ASSIGN TO "S23ST09G.DAT" ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(6).
FD G.
01 G-REC PIC X(3).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
PROCEDURE DIVISION.
DECLARATIVES.
USE-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON G.
USE-P.
    IF ST = "71"
        DISPLAY "CONTROL CHARACTER: REFUSED, OR READ WITH 00"
    ELSE
        DISPLAY "OTHER " ST
    END-IF
    STOP RUN.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "Ab 9.z" TO F-REC
    WRITE F-REC
    DISPLAY "WRITE " ST
    CLOSE F
    OPEN INPUT F
    READ F AT END DISPLAY "NO RECORD" END-READ
    DISPLAY "READ  " ST " " F-REC
    CLOSE F
    OPEN OUTPUT G
    MOVE "ABC" TO G-REC
    MOVE X"01" TO G-REC(2:1)
    WRITE G-REC
    CLOSE G
    OPEN INPUT G
    READ G AT END DISPLAY "NO RECORD" END-READ
    IF ST = "00"
        DISPLAY "CONTROL CHARACTER: REFUSED, OR READ WITH 00"
    ELSE
        DISPLAY "OTHER " ST
    END-IF
    CLOSE G
    STOP RUN.
