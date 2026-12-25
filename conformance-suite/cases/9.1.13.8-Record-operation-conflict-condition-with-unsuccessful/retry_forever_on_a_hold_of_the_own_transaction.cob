*>--- conformance-case
*> id: retry_forever_on_a_hold_of_the_own_transaction
*> rules: [GR-9.1.13.8-2, DOC-A.1-109]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-34, A.4.3, A.4.7]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: "The implementor shall specify under what conditions a deadlock is detected" (§2023:9.1.13.8 GR2),
*> and which records a transaction holds is the implementor's too (docs/CONFORMANCE.md DOC-A.1-109 and DOC-A.1-152).
*> F's transaction holds the end of the sequential file. G, a connector of the same run unit that no APPLY COMMIT
*> clause names, writes to it with RETRY FOREVER. The transaction cannot end while the WRITE is executed, so WiseOwl
*> detects a deadlock: 52, in the USE procedure and after it. After the COMMIT the same WRITE is successful.
IDENTIFICATION DIVISION.
PROGRAM-ID. RFVTRAN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "rfvtran.dat" ORGANIZATION IS SEQUENTIAL
        SHARING WITH ALL OTHER FILE STATUS IS FS.
    SELECT G ASSIGN TO "rfvtran.dat" ORGANIZATION IS SEQUENTIAL
        LOCK MODE IS MANUAL SHARING WITH ALL OTHER FILE STATUS IS GS.
I-O-CONTROL.
    APPLY COMMIT ON F.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(2).
FD G.
01 G-REC PIC X(2).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 GS PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
G-ERROR SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON G.
G-SHOW.
    DISPLAY "USE G " GS.
END DECLARATIVES.
MAIN-LINE SECTION.
BEGIN.
    OPEN OUTPUT F
    WRITE F-REC FROM "C1"
    CLOSE F
    COMMIT
    OPEN EXTEND F
    WRITE F-REC FROM "X2"
    DISPLAY "F WRITE " FS
    OPEN EXTEND G
    WRITE G-REC FROM "G2" RETRY FOREVER
    DISPLAY "G WRITE " GS
    COMMIT
    WRITE G-REC FROM "G2" RETRY FOREVER
    DISPLAY "G WRITE AFTER COMMIT " GS
    CLOSE F G
    COMMIT
    STOP RUN.
