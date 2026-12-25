*>--- conformance-case
*> id: exception_location_without_location
*> rules: [RV-15.31.3-1, RV-15.32.3-1, RV-15.30.3-1]
*> accept: {from: 2023}
*> requires: [A.3-46]
*> source-format: free
*>---
*> The TURN directive has no LOCATION phrase, nor has the PERFORM
*> statement that enables the checking for EC-USER-P. §2023:15.30.3 RV1,
*> 15.31.3 RV1 and 15.32.3 RV1 give one space, one national space and
*> 63 spaces if the implementor does not save the location information.
*> One that saves it has a location and a statement to name, so the
*> location begins with NOLOC; and the statement is ADD, then RAISE. Any
*> other value is wrong.
*> Fails if the function gives another text, no character at all, or a
*> value of another length.
>>TURN EC-SIZE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. NOLOC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 9 VALUE 9.
01 LOC PIC X(80).
01 LOCN PIC N(80).
01 STM PIC X(63).
01 NAM PIC X(5).
01 LE PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    ADD 1 TO X
        ON SIZE ERROR DISPLAY "SIZE ERROR"
    END-ADD
    MOVE "ADD" TO NAM
    PERFORM CHECK-IT
    SET LAST EXCEPTION TO OFF
    PERFORM
        RAISE EXCEPTION EC-USER-P
      WHEN EC-USER-P
        DISPLAY "RAISED"
        MOVE "RAISE" TO NAM
        PERFORM CHECK-IT
    END-PERFORM
    STOP RUN.
CHECK-IT.
    MOVE FUNCTION EXCEPTION-LOCATION TO LOC
    MOVE FUNCTION EXCEPTION-LOCATION-N TO LOCN
    MOVE FUNCTION EXCEPTION-STATEMENT TO STM
    EVALUATE TRUE
        WHEN LOC = SPACES
                AND FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION) = 1
            DISPLAY "LOCATION OK"
        WHEN LOC (1:14) = "NOLOC; MAIN-P;"
            DISPLAY "LOCATION OK"
        WHEN OTHER
            DISPLAY "LOCATION WRONG"
    END-EVALUATE
    EVALUATE TRUE
        WHEN LOCN = SPACES
                AND FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION-N) = 1
            DISPLAY "LOCATION-N OK"
        WHEN LOCN (1:14) = N"NOLOC; MAIN-P;"
            DISPLAY "LOCATION-N OK"
        WHEN OTHER
            DISPLAY "LOCATION-N WRONG"
    END-EVALUATE
    IF STM = SPACES OR STM = NAM
        DISPLAY "STATEMENT OK"
    ELSE
        DISPLAY "STATEMENT WRONG"
    END-IF
    MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-STATEMENT) TO LE
    DISPLAY "LENGTH OF STATEMENT " LE.
