*>--- conformance-case
*> id: 2002-GR-9_1_14-2
*> rules: [2002-GR-9.1.14-2, 2014-GR-9.1.14-2, GR-9.1.15-2]
*> accept: {from: 2002}
*> requires: [A.3-32, A.4.7]
*> source-format: free
*> portable: unverified
*>---
*> §2002:9.1.14 GR2: "The sharing with read only mode restricts concurrent access to a physical file through file
*> connectors other than this one, to input mode." Two file connectors of one run unit show the three parts: the OPEN
*> with READ ONLY gives 61 while the other connector is open in the I-O mode; while it lasts, an I-O open of the other
*> gives 61 and an input open 00; and the lock of a record gives 51 to the other connector until the holder is closed.
*> Only the locked record itself is read, so a lock of a whole block gives the same lines. A compiler that grants one of
*> the refused requests, or that ignores the lock, prints another line.
*> The later texts have the same rule: §2014:9.1.14 GR2, §2023:9.1.15 GR2.
IDENTIFICATION DIVISION.
PROGRAM-ID. RDONLY.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FW ASSIGN TO "RDONLY"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS SEQUENTIAL
        FILE STATUS IS SW.
    SELECT FA ASSIGN TO "RDONLY"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM
        RELATIVE KEY IS KA
        LOCK MODE IS MANUAL
        FILE STATUS IS SA.
    SELECT FB ASSIGN TO "RDONLY"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM
        RELATIVE KEY IS KB
        LOCK MODE IS MANUAL
        FILE STATUS IS SB.
DATA DIVISION.
FILE SECTION.
FD  FW.
01  RW PIC X(4).
FD  FA.
01  RA PIC X(4).
FD  FB.
01  RB PIC X(4).
WORKING-STORAGE SECTION.
01  SW PIC XX VALUE "??".
01  KA PIC 9(4).
01  SA PIC XX VALUE "??".
01  KB PIC 9(4).
01  SB PIC XX VALUE "??".
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT FW
    MOVE "ONE " TO RW
    WRITE RW
    CLOSE FW
    OPEN I-O SHARING WITH ALL OTHER FA
    DISPLAY "A I-O " SA
    OPEN INPUT SHARING WITH READ ONLY FB
    DISPLAY "B READ ONLY, A I-O " SB
    CLOSE FA
    OPEN INPUT SHARING WITH READ ONLY FB
    DISPLAY "B READ ONLY, FILE FREE " SB
    OPEN I-O SHARING WITH ALL OTHER FA
    DISPLAY "A I-O WHILE B " SA
    OPEN INPUT SHARING WITH ALL OTHER FA
    DISPLAY "A INPUT WHILE B " SA
    MOVE 1 TO KA
    MOVE 1 TO KB
    READ FB WITH LOCK
    DISPLAY "B LOCKS " SB
    READ FA
    DISPLAY "A READS LOCKED " SA
    CLOSE FB
    READ FA
    DISPLAY "A READS FREE " SA " " RA
    CLOSE FA
    STOP RUN.
