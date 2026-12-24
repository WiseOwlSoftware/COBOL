*>--- conformance-case
*> id: 2002-GR-9_1_15-p3
*> rules: [2002-GR-9.1.15-p3, 2014-GR-9.1.15-p3, GR-9.1.16-p3]
*> accept: {from: 2002}
*> requires: [A.3-32, A.4.7]
*> source-format: free
*> portable: unverified
*>---
*> §2002:9.1.15 p3: "For manual single-record and multiple-record locking, the application controls the setting and
*> releasing of locks by the use of locking phrases on input-output statements and the use of the UNLOCK statement." A
*> second file connector finds out whether the lock exists. A READ of the first connector without a locking phrase sets
*> no lock, the READ WITH LOCK sets it (51 for the second connector), and the UNLOCK statement releases it. A compiler
*> that locks on every READ, that does not lock with the phrase, or whose UNLOCK releases nothing, prints another line.
*> The later texts have the same rule: §2014:9.1.15 p3, §2023:9.1.16 p3.
IDENTIFICATION DIVISION.
PROGRAM-ID. LKMAN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FW ASSIGN TO "LKMAN"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS SEQUENTIAL
        FILE STATUS IS SW.
    SELECT FA ASSIGN TO "LKMAN"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM
        RELATIVE KEY IS KA
        SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL
        FILE STATUS IS SA.
    SELECT FB ASSIGN TO "LKMAN"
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
    READ FA
    DISPLAY "A READS, NO LOCK PHRASE " SA
    READ FB
    DISPLAY "B READS " SB
    READ FA WITH LOCK
    DISPLAY "A READS WITH LOCK " SA
    READ FB
    DISPLAY "B READS LOCKED " SB
    UNLOCK FA RECORD
    DISPLAY "A UNLOCKS " SA
    READ FB
    DISPLAY "B READS FREE " SB " " RB
    CLOSE FA
    CLOSE FB
    STOP RUN.
