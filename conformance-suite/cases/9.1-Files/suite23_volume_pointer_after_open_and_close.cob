*>--- conformance-case
*> id: suite23_volume_pointer_after_open_and_close
*> rules: [GR-9.1.10-p1]
*> accept: {from: 2023}
*> requires: [A.3-34]
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.1.10: "The current volume pointer is a conceptual entity used in this document to facilitate exact
*> specification of the current physical volume of a sequential file. The status of the current volume pointer
*> is affected by the CLOSE, OPEN, READ, and WRITE statements."
*> The pointer itself is not visible; what it stands for is where the statements act in a sequential file. An
*> OPEN INPUT after a CLOSE begins again at the first record, however far the file was read before; an OPEN
*> EXTEND goes on after the last one; READ and WRITE move on by one record.
*> Fails if OPEN or CLOSE leaves the place where it was: the second reading would begin with TWO, or the
*> record of the extend mode would take the place of ONE.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23VOLP.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23VOLP.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(5).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "ONE" TO F-REC
    WRITE F-REC
    MOVE "TWO" TO F-REC
    WRITE F-REC
    CLOSE F
    OPEN EXTEND F
    MOVE "THREE" TO F-REC
    WRITE F-REC
    CLOSE F
    OPEN INPUT F
    PERFORM READ-ONE
    CLOSE F
    OPEN INPUT F
    PERFORM READ-ONE 4 TIMES
    CLOSE F
    STOP RUN.
READ-ONE.
    READ F
        AT END DISPLAY "END " ST
        NOT AT END DISPLAY "READ " F-REC
    END-READ.
