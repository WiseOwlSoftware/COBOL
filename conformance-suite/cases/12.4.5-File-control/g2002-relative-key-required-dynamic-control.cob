*>--- conformance-case
*> id: g2002-relative-key-required-dynamic-control
*> rules: [SR-12.4.5.2-10, 2014-SR-12.4.4.2-10, 2002-SR-12.3.4.2-11]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of g2002-relative-key-required-dynamic:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. P699LKRBK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RLF ASSIGN TO "P699LKRBK.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC RELATIVE KEY IS RK.
DATA DIVISION.
FILE SECTION.
FD RLF.
01 RL-REC PIC X(8).
WORKING-STORAGE SECTION.
01 RK PIC 9(4).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT RLF
    CLOSE RLF
    STOP RUN.
