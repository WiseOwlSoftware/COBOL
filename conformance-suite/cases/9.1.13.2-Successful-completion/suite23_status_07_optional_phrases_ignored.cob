*>--- conformance-case
*> id: suite23_status_07_optional_phrases_ignored
*> rules: [GR-9.1.13.2-6]
*> accept: {from: 2023}
*> requires: [A.3-28, A.3-29, A.3-30, A.3-33]
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.1.13.2: "I-O status = 07. An OPEN or CLOSE statement is successfully executed but a CLOSE statement with the NO
*> REWIND, REEL/UNIT, or FOR REMOVAL phrase or an OPEN statement with the NO REWIND phrase references a physical file on a
*> non-reel/unit medium."
*> The file is on such a medium. OPEN OUTPUT and OPEN INPUT with NO REWIND set 07 and are successful: the record is
*> written and read. CLOSE with REEL, UNIT and UNIT FOR REMOVAL sets 07 and leaves the file in its open mode with its position
*> unchanged (§2023:14.9.6.4 GR3 e), so the three READ statements between them give the three records in order. CLOSE WITH NO
*> REWIND sets 07 and closes the file (GR3 g), so that it can be opened again; OPEN and CLOSE without a phrase set 00.
*> Fails if one of the five statements sets another status, or if a CLOSE with REEL or UNIT closes or moves the file.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ST07.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23ST07.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(2).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F WITH NO REWIND
    DISPLAY "OPEN OUTPUT NO REWIND " ST
    MOVE "R1" TO F-REC
    WRITE F-REC
    MOVE "R2" TO F-REC
    WRITE F-REC
    MOVE "R3" TO F-REC
    WRITE F-REC
    CLOSE F WITH NO REWIND
    DISPLAY "CLOSE NO REWIND " ST
    OPEN INPUT F WITH NO REWIND
    DISPLAY "OPEN INPUT NO REWIND " ST
    PERFORM READ-ONE
    CLOSE F REEL
    DISPLAY "CLOSE REEL " ST
    PERFORM READ-ONE
    CLOSE F UNIT
    DISPLAY "CLOSE UNIT " ST
    PERFORM READ-ONE
    CLOSE F UNIT FOR REMOVAL
    DISPLAY "CLOSE UNIT FOR REMOVAL " ST
    READ F AT END DISPLAY "AT END" END-READ
    CLOSE F
    DISPLAY "CLOSE " ST
    OPEN INPUT F
    DISPLAY "OPEN INPUT " ST
    CLOSE F
    STOP RUN.
READ-ONE.
    READ F AT END MOVE "??" TO F-REC END-READ
    DISPLAY "READ " F-REC " " ST.
