*>--- conformance-case
*> id: g2023-file-status-occurs-control
*> rules: [SR-12.4.5.8.3-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of g2023-file-status-occurs:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. P354RKOCBK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RLF ASSIGN TO "P354RKOCBK.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS WS-R2
        FILE STATUS IS WS-FS.
DATA DIVISION.
FILE SECTION.
FD RLF.
01 RL-REC PIC X(8).
WORKING-STORAGE SECTION.
01 WS-RKT.
   05 WS-FS PIC XX.
01 WS-R2 PIC 9(4).
PROCEDURE DIVISION.
MAIN.
    DISPLAY "DONE"
    STOP RUN.
