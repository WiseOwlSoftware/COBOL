*>--- conformance-case
*> id: pb699-relative-key-required-entry-only-control
*> rules: [SR-12.4.5.2-10, 2014-FMT-12.4.4.1, 2014-SR-12.4.4.2-10,
*>    2002-SR-12.3.4.2-11]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb699-relative-key-required-entry-only:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. P699LKRK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RLF ASSIGN TO "p699lkrK.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM RELATIVE KEY IS WS-RK.
DATA DIVISION.
FILE SECTION.
FD RLF.
01 RL-REC PIC X(8).
WORKING-STORAGE SECTION.
01 WS-RK PIC 9(4).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT RLF
    CLOSE RLF
    STOP RUN.
