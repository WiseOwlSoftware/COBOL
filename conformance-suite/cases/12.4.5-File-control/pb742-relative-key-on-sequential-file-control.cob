*>--- conformance-case
*> id: pb742-relative-key-on-sequential-file-control
*> rules: [SR-12.4.5.2-9, 2014-SR-12.4.4.2-9, 2002-SR-12.3.4.2-10]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb742-relative-key-on-sequential-file:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB742SEQRLK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RLF ASSIGN TO "pb742seqrlK.dat"
        ORGANIZATION IS RELATIVE
        RELATIVE KEY IS WS-RK.
DATA DIVISION.
FILE SECTION.
FD RLF.
01 RL-REC PIC X(10).
WORKING-STORAGE SECTION.
01 WS-RK PIC 9(4).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT RLF
    CLOSE RLF
    STOP RUN.
