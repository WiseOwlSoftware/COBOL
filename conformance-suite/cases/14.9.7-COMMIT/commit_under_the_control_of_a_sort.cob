*>--- conformance-case
*> id: commit_under_the_control_of_a_sort
*> rules: [GR-14.9.7.4-2, RV-15.32.3-3]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-46, A.4.3]
*> source-format: free
*>---
*> §2023:14.9.7.4 GR2: "If this statement is attempted to be executed under the control of a recursive runtime
*> element or a file SORT or MERGE statement, then the exception condition EC-FLOW-COMMIT is set to exist."
*> The input procedure of a file SORT calls CUSSUB, which executes COMMIT. The clause of the caller is active.
*> CUSSUB displays the condition in its USE procedure and ends the run unit. Before the SORT statement the same
*> program executes COMMIT without a condition.
*> The statement that caused the condition is COMMIT, a name of Table 12 (§2023:15.32.3 RV3).
*> A compiler that commits under the SORT displays COMMITTED twice, and SORTED.
>>TURN EC-FLOW-COMMIT CHECKING ON WITH LOCATION
IDENTIFICATION DIVISION.
PROGRAM-ID. CUSMAIN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SWK ASSIGN TO "cuswk.tmp".
    SELECT OUTF ASSIGN TO "cusout.dat" ORGANIZATION IS SEQUENTIAL.
I-O-CONTROL.
    APPLY COMMIT ON WS-X.
DATA DIVISION.
FILE SECTION.
SD SWK.
01 SREC PIC X(4).
FD OUTF.
01 OREC PIC X(4).
WORKING-STORAGE SECTION.
01 WS-X PIC 9 VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    CALL "CUSSUB"
    SORT SWK ON ASCENDING KEY SREC INPUT PROCEDURE IS IN-P GIVING OUTF
    DISPLAY "SORTED"
    STOP RUN.
IN-P.
    MOVE "AAAA" TO SREC
    RELEASE SREC
    DISPLAY "INPUT PROCEDURE"
    CALL "CUSSUB".
END PROGRAM CUSMAIN.
IDENTIFICATION DIVISION.
PROGRAM-ID. CUSSUB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 EXC PIC X(31).
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-FLOW-COMMIT.
D-P.
    MOVE FUNCTION EXCEPTION-STATUS TO EXC
    DISPLAY "CONDITION " EXC
    MOVE FUNCTION EXCEPTION-STATEMENT TO EXC
    DISPLAY "STATEMENT " EXC
    STOP RUN.
END DECLARATIVES.
M SECTION.
M-P.
    COMMIT
    DISPLAY "COMMITTED"
    GOBACK.
END PROGRAM CUSSUB.
