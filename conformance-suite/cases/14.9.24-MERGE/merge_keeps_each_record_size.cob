*>--- conformance-case
*> id: merge_keeps_each_record_size
*> rules: [GR-14.9.24.4-7, 2014-GR-14.9.23.3-7, 2002-GR-14.8.23.3-7,
*>    2002-GR-14.8.23.3-2, 2014-GR-14.9.23.3-2, GR-14.9.24.4-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.24.4 GR7 b) (§2014:14.9.23.3 GR7, §2002:14.8.23.3 GR7): for variable-length records "the size of
*> any record written to file-name-1 is the size of that record when it was read from file-name-2 or file-name-3,
*> regardless of the content of the data item referenced by the DEPENDING ON phrase of either a RECORD IS VARYING
*> clause or an OCCURS clause specified in the sort-merge file description entry for file-name-1."
*> The two files hold a record of 3 characters and one of 6, and the data item of the sort-merge file has 5 when
*> the MERGE begins. After each RETURN it has the size of the record returned (§2023:13.18.43.4 GR15): 3, then 6.
*> A compiler that takes the size from the data item displays 5 twice; one that takes the maximum displays 6
*> twice.
IDENTIFICATION DIVISION.
PROGRAM-ID. MKERS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT U1 ASSIGN TO "mkers1.dat".
    SELECT U2 ASSIGN TO "mkers2.dat".
    SELECT SW ASSIGN TO "mkers.srt".
DATA DIVISION.
FILE SECTION.
FD U1 RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS DEPENDING ON L.
01 U1-R PIC X(6).
FD U2 RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS DEPENDING ON L.
01 U2-R PIC X(6).
SD SW RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS DEPENDING ON LV.
01 SW-R.
   05 SW-K PIC 9.
   05 FILLER PIC X(5).
WORKING-STORAGE SECTION.
01 L PIC 9.
01 LV PIC 9.
01 LV-X PIC X.
01 E PIC 9 VALUE 0.
PROCEDURE DIVISION.
M-P.
    OPEN OUTPUT U1 U2
    MOVE 3 TO L
    MOVE "1AB" TO U1-R
    WRITE U1-R
    MOVE 6 TO L
    MOVE "2BCDEF" TO U2-R
    WRITE U2-R
    CLOSE U1 U2
    MOVE 5 TO LV
    MERGE SW ASCENDING KEY SW-K USING U1 U2 OUTPUT PROCEDURE O-P
    STOP RUN.
O-P.
    PERFORM UNTIL E = 1
        RETURN SW
            AT END MOVE 1 TO E
            NOT AT END
                MOVE LV TO LV-X
                DISPLAY LV-X " " SW-R(1:LV)
        END-RETURN
    END-PERFORM.
