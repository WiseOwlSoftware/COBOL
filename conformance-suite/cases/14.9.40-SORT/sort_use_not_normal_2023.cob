*>--- conformance-case
*> id: sort_use_not_normal_2023
*> rules: [GR-14.9.40.4-17]
*> accept: {from: 2023}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.40.4 GR17: "If a USE procedure invoked while a format 1 SORT statement is active does not complete normally,
*> the SORT statement is terminated."
*>   1 the USE procedure falls off its end, which is normal completion: the input procedure goes on after the RAISE
*>     statement and the records B and A come back sorted.
*>   2 the USE procedure executes RESUME, so it does not complete normally (§2023:14.6.13.1.2 GR1). The SORT ends there, and
*>     its record D with it: the SORT at LANDED, which uses the same file, returns its own record C alone.
*> Fails if leg 1 ends the SORT, if leg 2 goes on in the input procedure or runs the output procedure, or if D is still in
*> the sort file at LANDED.
IDENTIFICATION DIVISION.
PROGRAM-ID. SORTUSENN23.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
SPECIAL-NAMES.
    ALPHABET SUITE-SEQUENCE IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT S ASSIGN TO "sortusenn.tmp".
DATA DIVISION.
FILE SECTION.
SD S.
01 SR PIC X.
WORKING-STORAGE SECTION.
01 AT-END-SEEN PIC X.
>>TURN EC-USER-KEEP EC-USER-LEAVE CHECKING ON
PROCEDURE DIVISION.
DECLARATIVES.
D-KEEP SECTION.
    USE AFTER EXCEPTION CONDITION EC-USER-KEEP.
D-KEEP-1.
    DISPLAY "1 USE".
D-LEAVE SECTION.
    USE AFTER EXCEPTION CONDITION EC-USER-LEAVE.
D-LEAVE-1.
    DISPLAY "2 USE".
    RESUME AT LANDED.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    SORT S ON ASCENDING KEY SR
        INPUT PROCEDURE IS IN-KEEP
        OUTPUT PROCEDURE IS OUT-P.
    DISPLAY "1 AFTER SORT".
    SORT S ON ASCENDING KEY SR
        INPUT PROCEDURE IS IN-LEAVE
        OUTPUT PROCEDURE IS OUT-P.
    DISPLAY "2 NOT REACHED".
LANDED.
    DISPLAY "2 LANDED".
    SORT S ON ASCENDING KEY SR
        INPUT PROCEDURE IS IN-LAST
        OUTPUT PROCEDURE IS OUT-P.
    DISPLAY "DONE".
    STOP RUN.
IN-KEEP SECTION.
IN-KEEP-P.
    MOVE "B" TO SR.
    RELEASE SR.
    RAISE EXCEPTION EC-USER-KEEP.
    DISPLAY "1 GOES ON".
    MOVE "A" TO SR.
    RELEASE SR.
IN-LEAVE SECTION.
IN-LEAVE-P.
    MOVE "D" TO SR.
    RELEASE SR.
    RAISE EXCEPTION EC-USER-LEAVE.
    DISPLAY "2 GOES ON".
IN-LAST SECTION.
IN-LAST-P.
    MOVE "C" TO SR.
    RELEASE SR.
OUT-P SECTION.
OUT-P-1.
    MOVE "N" TO AT-END-SEEN.
    PERFORM UNTIL AT-END-SEEN = "Y"
        RETURN S
            AT END MOVE "Y" TO AT-END-SEEN
            NOT AT END DISPLAY "RECORD " SR
        END-RETURN
    END-PERFORM.
