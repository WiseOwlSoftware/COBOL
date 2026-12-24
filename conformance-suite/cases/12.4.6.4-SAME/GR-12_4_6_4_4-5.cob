*>--- conformance-case
*> id: GR-12_4_6_4_4-5
*> rules: [GR-12.4.6.4.4-5]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.6.4.4 GR5: "During the processing of a SORT or MERGE statement that refers to a sort or merge file named in a
*> sort-merge-area format SAME clause, any non-sort and non-merge files associated with file-names specified in that
*> clause shall not be in the open mode."
*> WORK-FILE is named in the clause with SORT-FILE. The program closes it before the SORT and opens it after: the
*> records of the statement come back in order, and WORK-FILE holds the record that it was given. FREE-FILE is not in the clause, so it
*> stays open, and the output procedure writes to it.
*> Fails if a closed file of the clause is damaged by the SORT, if a SORT loses a record, or if a file outside the
*> clause may not be open.
IDENTIFICATION DIVISION.
PROGRAM-ID. SAMESRT.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SORT-FILE ASSIGN TO "SRTWORK".
    SELECT WORK-FILE ASSIGN TO "WORKF.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT FREE-FILE ASSIGN TO "FREEF.DAT" ORGANIZATION IS SEQUENTIAL.
I-O-CONTROL.
    SAME SORT AREA FOR SORT-FILE WORK-FILE.
DATA DIVISION.
FILE SECTION.
SD SORT-FILE.
01 SORT-REC PIC 9(3).
FD WORK-FILE.
01 WORK-REC PIC X(3).
FD FREE-FILE.
01 FREE-REC PIC X(3).
WORKING-STORAGE SECTION.
01 WS-EOF PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT WORK-FILE
    MOVE "777" TO WORK-REC
    WRITE WORK-REC
    CLOSE WORK-FILE
    OPEN OUTPUT FREE-FILE
    SORT SORT-FILE ON ASCENDING KEY SORT-REC INPUT PROCEDURE IS IN-PROC OUTPUT PROCEDURE IS OUT-PROC
    CLOSE FREE-FILE
    OPEN INPUT WORK-FILE
    READ WORK-FILE AT END MOVE "???" TO WORK-REC END-READ
    DISPLAY "WORK " WORK-REC
    CLOSE WORK-FILE
    OPEN INPUT FREE-FILE
    PERFORM 3 TIMES
        READ FREE-FILE AT END MOVE "???" TO FREE-REC END-READ
        DISPLAY "FREE " FREE-REC
    END-PERFORM
    CLOSE FREE-FILE
    STOP RUN.
IN-PROC.
    MOVE 300 TO SORT-REC
    RELEASE SORT-REC
    MOVE 100 TO SORT-REC
    RELEASE SORT-REC
    MOVE 200 TO SORT-REC
    RELEASE SORT-REC.
OUT-PROC.
    PERFORM UNTIL WS-EOF = "Y"
        RETURN SORT-FILE RECORD INTO FREE-REC
            AT END MOVE "Y" TO WS-EOF
            NOT AT END WRITE FREE-REC
        END-RETURN
    END-PERFORM.
