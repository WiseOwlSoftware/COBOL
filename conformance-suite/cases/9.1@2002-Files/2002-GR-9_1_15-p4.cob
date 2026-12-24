*>--- conformance-case
*> id: 2002-GR-9_1_15-p4
*> rules: [2002-GR-9.1.15-p4, 2014-GR-9.1.15-p4, GR-9.1.16-p4]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-35, A.4.7]
*> source-format: free
*> portable: unverified
*>---
*> §2002:9.1.15 p4: "While locked by a given file connector, a record is not accessible to another file connector in the
*> same or a different run unit, except by the execution of a READ statement with the IGNORING LOCK phrase. A locked
*> record may be re-accessed by the same file connector that holds the lock." The second file connector gets 51 for the
*> locked record and reads it with IGNORING LOCK; the holder reads it again and rewrites it. After the holder is closed,
*> the second connector reads the new content. A compiler that lets the second connector read without IGNORING LOCK,
*> that refuses the phrase, or that refuses the holder its own record, prints another line. A second run unit is not
*> shown.
*> The later texts have the same rule: §2014:9.1.15 p4, §2023:9.1.16 p4.
IDENTIFICATION DIVISION.
PROGRAM-ID. LKHOLD.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FW ASSIGN TO "LKHOLD"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS SEQUENTIAL
        FILE STATUS IS SW.
    SELECT FA ASSIGN TO "LKHOLD"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM
        RELATIVE KEY IS KA
        SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL
        FILE STATUS IS SA.
    SELECT FB ASSIGN TO "LKHOLD"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM
        RELATIVE KEY IS KB
        SHARING WITH ALL OTHER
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
    OPEN I-O FA
    OPEN I-O FB
    MOVE 1 TO KA
    MOVE 1 TO KB
    READ FA WITH LOCK
    DISPLAY "A LOCKS " SA
    READ FB
    DISPLAY "B READS " SB
    READ FB IGNORING LOCK
    DISPLAY "B IGNORES " SB " " RB
    READ FA WITH LOCK
    DISPLAY "A RE-READS " SA " " RA
    MOVE "NEW " TO RA
    REWRITE RA
    DISPLAY "A REWRITES " SA
    CLOSE FA
    READ FB
    DISPLAY "B READS FREE " SB " " RB
    CLOSE FB
    STOP RUN.
