*>--- conformance-case
*> id: start_leaves_the_record_area
*> rules: [GR-14.9.41.4-2, GR-14.9.41.4-6, 2014-GR-14.9.37.3-2, 2014-GR-14.9.37.3-6, 2002-GR-14.8.37.3-2,
*>    2002-GR-14.8.37.3-6, 2002-GR-9.1.12-p1, 2014-GR-9.1.12-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.41.4 GR2: "The execution of the START statement does not alter either the content of the record area or the content of
*> the data item referenced by the data-name specified in the DEPENDING ON phrase of the RECORD clause associated with file-name-1."
*> GR6: "Transfer of control following the successful or unsuccessful execution of the START operation depends on the presence or
*> absence of the optional INVALID KEY and NOT INVALID KEY phrases".
*> The area holds KEEPIT and L 6. START finds record 2, whose length is 3, and then no record 9; both keep the two. START FIRST has
*> the NOT INVALID KEY phrase alone. The READ after it is the control: it brings ONE1 and the length 4.
*> Fails if START loads the record or its length, or runs the phrase of the other outcome, or none.
IDENTIFICATION DIVISION.
PROGRAM-ID. STAREA23.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "starea.dat" ORGANIZATION RELATIVE ACCESS DYNAMIC RELATIVE KEY IS K FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS DEPENDING ON L.
01 R PIC X(6).
WORKING-STORAGE SECTION.
01 K PIC 99.
01 L PIC 9.
01 LE PIC Z9.
01 ST PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE 1 TO K MOVE 4 TO L MOVE "ONE1" TO R WRITE R
    MOVE 2 TO K MOVE 3 TO L MOVE "TWO" TO R WRITE R
    CLOSE F
    OPEN INPUT F
    MOVE 6 TO L MOVE "KEEPIT" TO R
    MOVE 2 TO K
    START F KEY IS EQUAL TO K
        INVALID KEY DISPLAY "INVALID" NOT INVALID KEY DISPLAY "SUCCESS " ST
    END-START
    MOVE L TO LE DISPLAY "AREA " R " LENGTH" LE
    MOVE 9 TO K
    START F KEY IS EQUAL TO K
        INVALID KEY DISPLAY "INVALID " ST NOT INVALID KEY DISPLAY "SUCCESS"
    END-START
    MOVE L TO LE DISPLAY "AREA " R " LENGTH" LE
    START F FIRST
        NOT INVALID KEY DISPLAY "FIRST FOUND"
    END-START
    READ F NEXT AT END DISPLAY "NONE" END-READ
    MOVE L TO LE DISPLAY "READ " R(1:4) " LENGTH" LE
    CLOSE F
    STOP RUN.
