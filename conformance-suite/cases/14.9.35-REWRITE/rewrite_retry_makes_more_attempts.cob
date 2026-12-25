*>--- conformance-case
*> id: rewrite_retry_makes_more_attempts
*> rules: [2014-GR-14.9.33.3-10, 2002-GR-14.8.33.3-10, GR-14.9.35.4-11]
*> accept: {from: 2002}
*> requires: [A.4.7, A.4.12, A.3-32, A.3-35]
*> source-format: free
*>---
*> §2014:14.9.33.3 GR10 (§2002:14.8.33.3 GR10, §2023:14.9.35.4 GR11): "If the RETRY phrase is specified, additional
*> attempts may be made to rewrite the record", and without it "the record operation conflict condition exists."
*> FA holds a lock on the record. The REWRITE through FB without the phrase is unsuccessful, 51. In the second one the
*> number of attempts is given by a function that releases the lock: the statement evaluates the phrase and an attempt
*> after that evaluation succeeds, 00, and the record read back is NEW2. The rules do not fix whether an attempt
*> precedes the evaluation; that a later attempt succeeds after a first one was refused takes a second run unit, which
*> the suite does not have.
*> A compiler that parses the phrase and ignores it gives 51 twice and never replaces DATA.
IDENTIFICATION DIVISION.
FUNCTION-ID. RWRTF.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FA ASSIGN TO "rwrt.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL LOCK MODE IS MANUAL SHARING WITH ALL OTHER.
DATA DIVISION.
FILE SECTION.
FD FA IS EXTERNAL.
01 FA-R PIC X(4).
LINKAGE SECTION.
01 TRIES PIC 9.
PROCEDURE DIVISION RETURNING TRIES.
P1.
    UNLOCK FA RECORDS
    MOVE 3 TO TRIES
    GOBACK.
END FUNCTION RWRTF.
IDENTIFICATION DIVISION.
PROGRAM-ID. RWRTM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION RWRTF.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SEED ASSIGN TO "rwrt.dat" ORGANIZATION IS RELATIVE.
    SELECT FA ASSIGN TO "rwrt.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL LOCK MODE IS MANUAL SHARING WITH ALL OTHER.
    SELECT FB ASSIGN TO "rwrt.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS K LOCK MODE IS MANUAL SHARING WITH ALL OTHER
        FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD SEED.
01 SEED-R PIC X(4).
FD FA IS EXTERNAL.
01 FA-R PIC X(4).
FD FB.
01 FB-R PIC X(4).
WORKING-STORAGE SECTION.
01 K PIC 9 VALUE 1.
01 ST PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
E-1 SECTION.
    USE AFTER STANDARD ERROR PROCEDURE ON FB.
E-1-P.
    DISPLAY "USE PROCEDURE"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
M-P.
    OPEN OUTPUT SEED
    WRITE SEED-R FROM "DATA"
    CLOSE SEED
    OPEN I-O FA
    OPEN I-O FB
    READ FA WITH LOCK AT END DISPLAY "NO RECORD" END-READ
    MOVE "NEW1" TO FB-R
    REWRITE FB-R
    DISPLAY "WITHOUT RETRY " ST
    MOVE "NEW2" TO FB-R
    REWRITE FB-R RETRY FUNCTION RWRTF TIMES
    DISPLAY "WITH RETRY " ST
    MOVE SPACES TO FB-R
    READ FB RECORD
    DISPLAY "RECORD " FB-R
    CLOSE FA FB
    STOP RUN.
END PROGRAM RWRTM.
