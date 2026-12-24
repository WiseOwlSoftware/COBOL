*>--- conformance-case
*> id: suite23_status_39_or_not_validated
*> rules: [GR-9.1.13.6-7]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.1.13.6: "I-O status = 39. The OPEN or DELETE FILE statement is unsuccessful because a conflict has
*> been detected between the fixed file attributes and the attributes specified for that file in the source
*> unit."
*> FI is created as an indexed file, FR describes the same physical file as a relative one, a conflict in the
*> primary attribute (§2023:9.1.6). "The implementor defines which of the fixed-file attributes are validated"
*> (§2023:14.9.27.4 GR10), so the conflict may stay undetected and the OPEN be successful; if the OPEN is
*> unsuccessful because of it, the status is 39 and no other. The program accepts these two outcomes. 39 is a
*> fatal status, so the USE procedure ends the run unit. The first line shows that the OPEN of the file with
*> its own attributes has no conflict.
*> Fails if the conflict sets another status than 39 (OTHER and that status), or if attributes that agree are
*> refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ST39.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FI ASSIGN TO "S23ST39.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
        RECORD KEY IS I-KEY FILE STATUS IS ST.
    SELECT FR ASSIGN TO "S23ST39.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
        FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD FI.
01 I-REC.
    05 I-KEY PIC X(3).
    05 I-TXT PIC X(3).
FD FR.
01 R-REC PIC X(9).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
PROCEDURE DIVISION.
DECLARATIVES.
USE-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON FR.
USE-P.
    IF ST = "39"
        DISPLAY "CONFLICT 39 OR NOT DETECTED"
    ELSE
        DISPLAY "OTHER " ST
    END-IF
    STOP RUN.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT FI
    MOVE "KEYTXT" TO I-REC
    WRITE I-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    CLOSE FI
    OPEN INPUT FI
    DISPLAY "SAME ATTRIBUTES " ST
    CLOSE FI
    OPEN INPUT FR
    DISPLAY "CONFLICT 39 OR NOT DETECTED"
    CLOSE FR
    STOP RUN.
