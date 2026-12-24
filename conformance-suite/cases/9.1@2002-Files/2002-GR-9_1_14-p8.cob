*>--- conformance-case
*> id: 2002-GR-9_1_14-p8
*> rules: [2002-GR-9.1.14-p8, 2014-GR-9.1.14-p8, GR-9.1.15-p8]
*> accept: {from: 2002}
*> requires: [A.4.7]
*> source-format: free
*> portable: unverified
*>---
*> §2002:9.1.14 p8: "The setting of a file lock is part of the atomic operation of an I-O statement." §2023:9.1.15 p8:
*> "The successful opening of a file establishes a file lock for the applicable sharing rules". An OPEN that succeeds
*> has set the file lock when it is complete, so the next statement, an OPEN of the other connector, gives 61. An OPEN
*> that is refused has set none, so the last OPEN gives 00. A compiler that sets the lock later than the OPEN gives 00
*> for A WHILE B, and one that leaves a lock behind a refused OPEN gives 61 for NO LOCK LEFT. §2014:9.1.14 p8 has the
*> text of 2002.
IDENTIFICATION DIVISION.
PROGRAM-ID. LKATOM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FA ASSIGN TO "LKATOM"
        ORGANIZATION IS SEQUENTIAL
        LOCK MODE IS MANUAL
        FILE STATUS IS SA.
    SELECT FB ASSIGN TO "LKATOM"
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
    OPEN OUTPUT SHARING WITH NO OTHER FB
    DISPLAY "B CREATES " SB
    OPEN INPUT SHARING WITH ALL OTHER FA
    DISPLAY "A WHILE B " SA
    MOVE "DATA" TO RB
    WRITE RB
    CLOSE FB
    OPEN INPUT SHARING WITH ALL OTHER FB
    DISPLAY "B OPENS " SB
    OPEN INPUT SHARING WITH NO OTHER FA
    DISPLAY "A REFUSED " SA
    CLOSE FB
    OPEN INPUT SHARING WITH ALL OTHER FB
    DISPLAY "NO LOCK LEFT " SB
    CLOSE FB
    STOP RUN.
