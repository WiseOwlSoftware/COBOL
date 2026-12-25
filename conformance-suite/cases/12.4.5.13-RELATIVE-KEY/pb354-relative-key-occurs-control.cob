*>--- conformance-case
*> id: pb354-relative-key-occurs-control
*> rules: [SR-12.4.5.13.3-1, SR-12.4.5.8.3-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of pb354-relative-key-occurs:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. P354RKOCK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RLF ASSIGN TO "p354rkocK.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS WS-RK.
DATA DIVISION.
FILE SECTION.
FD RLF.
01 RL-REC PIC X(8).
WORKING-STORAGE SECTION.
01 WS-RKT.
   05 WS-RK PIC 9(4).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT RLF CLOSE RLF
    STOP RUN.
