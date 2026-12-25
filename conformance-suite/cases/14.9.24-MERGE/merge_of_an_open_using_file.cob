*>--- conformance-case
*> id: merge_of_an_open_using_file
*> rules: [GR-14.9.24.4-7, 2014-GR-14.9.23.3-7, 2002-GR-14.8.23.3-7]
*> accept: {from: 2002}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2023:14.9.24.4 GR7 (§2014:14.9.23.3 GR7, §2002:14.8.23.3 GR7): "At the start of execution of the MERGE
*> statement, the file connectors referenced by file-name-2 and file-name-3 shall not be in the open mode,
*> otherwise the EC-SORT-MERGE-FILE-OPEN exception condition is set to exist and the execution of the MERGE
*> statement terminates."
*> U1 is open when the MERGE begins. The condition is fatal and is checked. In 2002 and 2014 its USE procedure is
*> executed and ends the run. The 2023 text sends the condition to the rules of the MERGE statement
*> (§2023:14.6.13.1.3 GR2); there the same line is displayed by the USE procedure or by the statement after the
*> MERGE.
*> A compiler that merges the records enters the output procedure and displays OUTPUT PROCEDURE. One that raises
*> the condition of a second OPEN statement, or none, displays OTHER CONDITION.
>>TURN EC-SORT-MERGE-FILE-OPEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. MOUF.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT U1 ASSIGN TO "mouf1.dat".
    SELECT U2 ASSIGN TO "mouf2.dat".
    SELECT SW ASSIGN TO "mouf.srt".
DATA DIVISION.
FILE SECTION.
FD U1.
01 U1-R PIC 9(3).
FD U2.
01 U2-R PIC 9(3).
SD SW.
01 SW-R PIC 9(3).
WORKING-STORAGE SECTION.
01 E PIC 9 VALUE 0.
PROCEDURE DIVISION.
DECLARATIVES.
D-S SECTION.
    USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-FILE-OPEN.
D-P.
    PERFORM SHOW-CONDITION
    STOP RUN.
SHOW-CONDITION.
    IF FUNCTION EXCEPTION-STATUS = "EC-SORT-MERGE-FILE-OPEN"
        DISPLAY "U1 IS OPEN"
    ELSE
        DISPLAY "OTHER CONDITION"
    END-IF.
END DECLARATIVES.
MAIN SECTION.
M-P.
    OPEN OUTPUT U1 U2
    MOVE 111 TO U1-R
    WRITE U1-R
    MOVE 222 TO U2-R
    WRITE U2-R
    CLOSE U1 U2
    OPEN INPUT U1
    DISPLAY "BEFORE THE MERGE"
    MERGE SW ASCENDING KEY SW-R USING U1 U2 OUTPUT PROCEDURE O-S
    IF FUNCTION EXCEPTION-STATUS = "EC-SORT-MERGE-FILE-OPEN"
        DISPLAY "U1 IS OPEN"
    ELSE
        DISPLAY "OTHER CONDITION"
    END-IF
    STOP RUN.
O-S SECTION.
O-P.
    DISPLAY "OUTPUT PROCEDURE"
    PERFORM UNTIL E = 1
        RETURN SW AT END MOVE 1 TO E
        END-RETURN
    END-PERFORM.
