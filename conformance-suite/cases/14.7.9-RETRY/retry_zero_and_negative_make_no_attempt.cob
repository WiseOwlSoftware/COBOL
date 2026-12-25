*>--- conformance-case
*> id: retry_zero_and_negative_make_no_attempt
*> rules: [GR-14.7.9.3-4, 2014-GR-14.7.8.2-4]
*> accept: {from: 2014}
*> requires: [A.4.7, A.4.12, A.3-32]
*> source-format: free
*>---
*> §2023:14.7.9.3 GR4 a): "If the RETRY phrase is not specified or the result of the evaluation of arithmetic-
*> expression-1 or arithmetic-expression-2 is negative or zero, the statement is unsuccessful, the appropriate
*> value is placed in the I-O status associated with the file connector", "and execution proceeds as indicated
*> for unsuccessful execution in the applicable statement".
*> The record is locked through FA. Each READ through FB ends with the status 51 and the USE procedure, also when
*> the count or the number of seconds is zero or negative.
*> A compiler that takes a value of zero or less as an endless wait does not end.
IDENTIFICATION DIVISION.
PROGRAM-ID. RZNNA.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SEED ASSIGN TO "rznna.dat" ORGANIZATION IS RELATIVE.
    SELECT FA ASSIGN TO "rznna.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL LOCK MODE IS MANUAL SHARING WITH ALL OTHER.
    SELECT FB ASSIGN TO "rznna.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS K LOCK MODE IS MANUAL SHARING WITH ALL OTHER
        FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD SEED.
01 SEED-R PIC X(4).
FD FA.
01 FA-R PIC X(4).
FD FB.
01 FB-R PIC X(4).
WORKING-STORAGE SECTION.
01 K PIC 9 VALUE 1.
01 ST PIC XX.
01 N PIC S9 VALUE 0.
PROCEDURE DIVISION.
DECLARATIVES.
E-1 SECTION.
    USE AFTER STANDARD ERROR PROCEDURE ON FB.
E-1-P.
    DISPLAY "USE PROCEDURE " ST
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
    DISPLAY "NO PHRASE"
    READ FB
    DISPLAY "0 TIMES"
    READ FB RETRY N TIMES
    DISPLAY "0 SECONDS"
    READ FB RETRY FOR N SECONDS
    MOVE -2 TO N
    DISPLAY "-2 TIMES"
    READ FB RETRY N TIMES
    DISPLAY "-2 SECONDS"
    READ FB RETRY FOR N SECONDS
    UNLOCK FA RECORDS
    READ FB RETRY N TIMES
    DISPLAY "UNLOCKED " ST " " FB-R
    CLOSE FA FB
    STOP RUN.
