*>--- conformance-case
*> id: suite23_volume_pointer_after_open_and_close
*> rules: [GR-14.9.27.4-14, GR-14.9.27.4-15]
*> accept: {from: 2023}
*> requires: [A.3-34]
*> source-format: free
*>---
*> §2023:14.9.27.4 GR14: for a sequential file opened INPUT, "the file position indicator for that file connector is
*> set to 1". GR15: with EXTEND, "the OPEN statement positions the file immediately after the last logical record for
*> that file."
*> An OPEN INPUT after a CLOSE begins again at the first record, however far the file was read before; an OPEN
*> EXTEND goes on after the last one; READ and WRITE move on by one record. The current volume pointer
*> (§2023:9.1.10), which the same statements set, stays on the one volume of the file and is not visible: its row is
*> ruled so.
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
