*>--- conformance-case
*> id: unlock_not_open_42
*> rules: [GR-9.1.13.7-2, GR-14.9.47.4-1, GR-14.9.47.4-2, GR-14.9.47.4-3, 2014-GR-9.1.12.6-2, 2014-GR-14.9.43.3-1,
*>    2014-GR-14.9.43.3-2, 2014-GR-14.9.43.3-3, 2002-GR-9.1.12.6-2, 2002-GR-14.8.43.3-1, 2002-GR-14.8.43.3-2,
*>    2002-GR-14.8.43.3-3, GR-9.1.13.1-p1]
*> accept: {from: 2002}
*> requires: [A.4.7, A.4.12]
*> source-format: free
*>---
*> §2014:14.9.43.3 GR3: "The execution of the UNLOCK statement causes the value of the I-O status of the file connector
*> referenced by file-name-1 to be updated." §2014:14.9.43.3 GR2: "File-name-1 shall reference a file connector in the open
*> mode." §2014:9.1.12.6 GR2: "I-O status = 42. A CLOSE or UNLOCK statement is attempted for a file connector that is not in
*> an open mode." §2014:14.9.43.3 GR1: "The presence or absence of any record locks does not affect the success of the
*> execution of the UNLOCK statement."
*> The status item holds "--" before each UNLOCK, so an UNLOCK that updates no status shows it. Not open: 42, in the USE
*> procedure, which leaves by RESUME because the action after a fatal status is the implementor's (§2014:9.1.12). Open and
*> holding no lock: 00, no USE procedure.
IDENTIFICATION DIVISION.
PROGRAM-ID. UNLOCK42.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "unlock42.dat"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(4).
WORKING-STORAGE SECTION.
01 FS PIC XX VALUE "--".
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
D1-P.
    DISPLAY "USE " FS
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
M1.
    DISPLAY "NEVER OPENED"
    UNLOCK F
    OPEN OUTPUT F
    DISPLAY "OPEN " FS
    MOVE "AAAA" TO R
    WRITE R
    MOVE "--" TO FS
    UNLOCK F RECORDS
    DISPLAY "UNLOCK " FS
    CLOSE F
    DISPLAY "CLOSE " FS
    MOVE "--" TO FS
    UNLOCK F RECORD
    DISPLAY "END"
    STOP RUN.
