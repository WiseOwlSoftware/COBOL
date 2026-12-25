*>--- conformance-case
*> id: pb1080-file-status-three-characters
*> rules: [2014-SR-12.4.4.7.2-2, SR-12.4.5.8.3-2]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb1080-file-status-three-characters-control
*> source-format: free
*>---
*> The FILE STATUS item is three characters long.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB850FSAE.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQF ASSIGN TO "pb850fsae.dat"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS SQ-STATUS. *> <<
DATA DIVISION.
FILE SECTION.
FD SQF.
01 SQ-REC PIC X(10).
WORKING-STORAGE SECTION.
01 SQ-STATUS PIC X(3).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT SQF
    CLOSE SQF
    STOP RUN.
