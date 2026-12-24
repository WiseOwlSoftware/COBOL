*>--- conformance-case
*> id: retry_times_and_seconds_2023
*> rules: [GR-14.7.9.3-1, GR-14.7.9.3-2]
*> accept: {from: 2023}
*> requires: [A.3-32, A.4.7]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.7.9.3 GR1: "Arithmetic-expression-1 specifies the number of times after the initial failure that the mass storage
*> control system shall attempt to gain access to the locked resource and complete the requested input-output operation."
*> GR2: "Arithmetic-expression-2 specifies the number of seconds in the timeout period." The time between two attempts and
*> the number of them in a period are the implementor's, so the test holds what does not rest on them: while the other file
*> connector keeps the record locked, the attempts come to an end and the READ has the record operation conflict status 51;
*> when the record is free the same READ is successful with its record.
*> The operands are an arithmetic expression that is no integer (GR1 rounds it up), an integer one, and seconds.
*> Fails if an expression is refused, if the attempts never end, or if a READ reports another status or no record.
IDENTIFICATION DIVISION.
PROGRAM-ID. RETRYTS23.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FA ASSIGN TO "retryts.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS KA
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS SA.
    SELECT FB ASSIGN TO "retryts.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS KB
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS SB.
DATA DIVISION.
FILE SECTION.
FD FA.
01 RA PIC X(4).
FD FB.
01 RB PIC X(4).
WORKING-STORAGE SECTION.
01 KA PIC 99 VALUE 1.
01 KB PIC 99 VALUE 1.
01 SA PIC XX.
01 SB PIC XX.
01 HALF PIC 9V9 VALUE 0.5.
01 TWO PIC 9 VALUE 2.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT FA
    MOVE "GOOD" TO RA
    WRITE RA
    CLOSE FA
    OPEN I-O FA
    OPEN I-O FB
    READ FA WITH LOCK
    DISPLAY "LOCK " SA
    READ FB RETRY HALF TIMES WITH LOCK
    DISPLAY "HELD, HALF TIMES " SB
    READ FB RETRY TWO + 1 TIMES WITH LOCK
    DISPLAY "HELD, THREE TIMES " SB
    READ FB RETRY FOR TWO - 1 SECONDS WITH LOCK
    DISPLAY "HELD, ONE SECOND " SB
    UNLOCK FA
    MOVE SPACES TO RB
    READ FB RETRY HALF TIMES WITH LOCK
    DISPLAY "FREE, HALF TIMES " SB " " RB
    UNLOCK FB
    MOVE SPACES TO RB
    READ FB RETRY FOR TWO - 1 SECONDS WITH LOCK
    DISPLAY "FREE, ONE SECOND " SB " " RB
    CLOSE FA FB
    STOP RUN.
