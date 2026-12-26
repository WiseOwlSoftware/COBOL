*>--- conformance-case
*> id: exit_program_initial_with_active_report
*> rules: [2002-GR-14.8.13.3-6, 2014-GR-14.9.13.3-6, GR-14.9.18.4-2]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.11]
*> source-format: free
*>---
*> §2002:14.8.13.3 GR6 (§2014:14.9.13.3 GR6): when an initial program executes EXIT PROGRAM, "an implicit CANCEL
*> statement referencing that program is executed upon return to the calling runtime element. That implicit
*> CANCEL statement will not raise any exception conditions in the calling runtime element."
*> The initial program leaves its report file open and the report active, and the CANCEL closes the file. A CLOSE
*> statement for a file with an active report sets EC-REPORT-NOT-TERMINATED to exist (§2002:14.8.6.3 GR5,
*> §2014:14.9.6.3 GR5): the caller first does this itself, and its USE procedure displays the condition, so
*> checking works there. The program is called twice, the second time in its initial state.
*> A compiler that raises the condition of the implicit CANCEL in the caller displays CAUGHT once more for each
*> CALL.
>>TURN EC-REPORT-NOT-TERMINATED CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. EPIARM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "epiarm.txt".
DATA DIVISION.
FILE SECTION.
FD F REPORT IS R.
WORKING-STORAGE SECTION.
01 EXC PIC X(31).
REPORT SECTION.
RD R.
01 D1 TYPE DETAIL LINE PLUS 1 COLUMN 1 PIC XX VALUE "DE".
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-REPORT-NOT-TERMINATED.
D-P.
    MOVE FUNCTION EXCEPTION-STATUS TO EXC
    DISPLAY "CAUGHT " EXC.
END DECLARATIVES.
M SECTION.
M-P.
    OPEN OUTPUT F
    INITIATE R
    GENERATE D1
    DISPLAY "CLOSE WITH AN ACTIVE REPORT"
    CLOSE F
    CALL "EPIARS"
    DISPLAY "BACK"
    CALL "EPIARS"
    DISPLAY "BACK"
    STOP RUN.
END PROGRAM EPIARM.
IDENTIFICATION DIVISION.
PROGRAM-ID. EPIARS IS INITIAL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "epiars.txt".
DATA DIVISION.
FILE SECTION.
FD F REPORT IS R.
REPORT SECTION.
RD R.
01 D1 TYPE DETAIL LINE PLUS 1 COLUMN 1 PIC XX VALUE "DE".
PROCEDURE DIVISION.
M-P.
    OPEN OUTPUT F
    INITIATE R
    GENERATE D1
    DISPLAY "CALLED"
    EXIT PROGRAM.
END PROGRAM EPIARS.
