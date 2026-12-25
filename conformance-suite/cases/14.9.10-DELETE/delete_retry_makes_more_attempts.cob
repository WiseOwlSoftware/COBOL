*>--- conformance-case
*> id: delete_retry_makes_more_attempts
*> rules: [2002-GR-14.8.9.3-6, GR-14.9.10.4-6, 2014-GR-14.9.9.3-6]
*> accept: {from: 2002}
*> requires: [A.4.7, A.4.12, A.3-32, A.3-31]
*> source-format: free
*>---
*> §2002:14.8.9.3 GR6 (§2023:14.9.10.4 GR6): "If the RETRY phrase is specified, additional attempts may be made
*> to delete the record", and without it, or when the attempts do not succeed, "the record operation conflict
*> condition exists."
*> FA holds a lock on the record. The statement through FB without the phrase is unsuccessful, 51. In the second one
*> the number of attempts is given by a function that releases the lock: the statement evaluates the phrase and an
*> attempt after that evaluation succeeds, 00. The rules do not fix whether an attempt precedes the evaluation; that a
*> later attempt succeeds after a first one was refused takes a second run unit, which the suite does not have.
*> A compiler that ignores the phrase gives 51 twice.
IDENTIFICATION DIVISION.
FUNCTION-ID. DRMAF.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FA ASSIGN TO "drma.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL LOCK MODE IS MANUAL SHARING WITH ALL OTHER.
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
END FUNCTION DRMAF.
IDENTIFICATION DIVISION.
PROGRAM-ID. DRMAM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION DRMAF.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SEED ASSIGN TO "drma.dat" ORGANIZATION IS RELATIVE.
    SELECT FA ASSIGN TO "drma.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL LOCK MODE IS MANUAL SHARING WITH ALL OTHER.
    SELECT FB ASSIGN TO "drma.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS K LOCK MODE IS MANUAL SHARING WITH ALL OTHER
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
    DELETE FB RECORD
    DISPLAY "WITHOUT RETRY " ST
    DELETE FB RECORD RETRY FUNCTION DRMAF TIMES
    DISPLAY "WITH RETRY " ST
    CLOSE FA FB
    STOP RUN.
END PROGRAM DRMAM.
