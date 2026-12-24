*>--- conformance-case
*> id: pb742-record-key-on-sequential-file-control
*> rules: [SR-12.4.5.2-8, 2014-SR-12.4.4.2-8, 2002-SR-12.3.4.2-9]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb742-record-key-on-sequential-file:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB742SEQRKK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQF ASSIGN TO "pb742seqrkK.dat"
        ORGANIZATION IS INDEXED
        RECORD KEY IS SQ-KEY.
DATA DIVISION.
FILE SECTION.
FD SQF.
01 SQ-REC.
   05 SQ-KEY PIC X(5).
   05 SQ-DATA PIC X(5).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT SQF
    CLOSE SQF
    STOP RUN.
