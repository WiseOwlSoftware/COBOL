*>--- conformance-case
*> id: pb1080-file-status-in-file-section-control
*> rules: [2014-SR-12.4.4.7.2-2, SR-12.4.5.8.3-2]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb1080-file-status-in-file-section:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB850FSAEK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQF ASSIGN TO "pb850fsaeK.dat"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS SQ-STATUS.
DATA DIVISION.
FILE SECTION.
FD SQF.
01 SQ-REC PIC X(10).
01 SQ-FS PIC XX.
WORKING-STORAGE SECTION.
01 SQ-STATUS PIC XX.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT SQF
    CLOSE SQF
    STOP RUN.
