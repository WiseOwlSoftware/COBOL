*>--- conformance-case
*> id: 2002-GR-9_1_14-1
*> rules: [2002-GR-9.1.14-1, 2014-GR-9.1.14-1, GR-9.1.15-1]
*> accept: {from: 2002}
*> requires: [A.4.7]
*> source-format: free
*> portable: unverified
*>---
*> §2002:9.1.14 GR1: "The sharing with no other mode specifies exclusive access to a physical file." Two file connectors
*> of one run unit show both halves: the OPEN with NO OTHER gives 61 while the first connector has the file open, and an
*> OPEN through the first gives 61 while the second holds the file with NO OTHER. Each OPEN gives 00 when the other
*> connector is closed. A compiler that takes NO OTHER as a mode without effect gives 00 in place of 61. The last
*> sentence of the rule, on record locks, is not used here.
*> The later texts have the same rule: §2014:9.1.14 GR1, §2023:9.1.15 GR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. NOOTH.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FA ASSIGN TO "NOOTH"
        ORGANIZATION IS SEQUENTIAL
        LOCK MODE IS MANUAL
        FILE STATUS IS SA.
    SELECT FB ASSIGN TO "NOOTH"
        ORGANIZATION IS SEQUENTIAL
        LOCK MODE IS MANUAL
        FILE STATUS IS SB.
DATA DIVISION.
FILE SECTION.
FD  FA.
01  RA PIC X(4).
FD  FB.
01  RB PIC X(4).
WORKING-STORAGE SECTION.
01  SA PIC XX VALUE "??".
01  SB PIC XX VALUE "??".
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT SHARING WITH NO OTHER FA
    MOVE "DATA" TO RA
    WRITE RA
    CLOSE FA
    OPEN INPUT SHARING WITH ALL OTHER FA
    DISPLAY "A OPENS " SA
    OPEN INPUT SHARING WITH NO OTHER FB
    DISPLAY "B NO OTHER, FILE IN USE " SB
    CLOSE FA
    OPEN INPUT SHARING WITH NO OTHER FB
    DISPLAY "B NO OTHER, FILE FREE " SB
    OPEN INPUT SHARING WITH ALL OTHER FA
    DISPLAY "A WHILE B " SA
    CLOSE FB
    OPEN INPUT SHARING WITH ALL OTHER FA
    DISPLAY "A AFTER B " SA
    CLOSE FA
    STOP RUN.
