*>--- conformance-case
*> id: 2002-GR-13_16_22_3-12
*> rules: [2002-GR-13.16.22.3-12, 2014-GR-13.18.24.3-12, GR-13.18.24.4-12]
*> accept: {from: 2002}
*> requires: [A.4.8]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.22.3 GR12: "If the associated file connector is an external file connector, all file description entries
*> in the run unit that are associated with that file connector shall specify the same FORMAT clause." Two programs
*> describe one external file connector with the same FORMAT clause. The first opens the file and writes, the second
*> writes through the same connector without an OPEN statement, and the first writes again. The file then holds three
*> records.
*> A compiler that takes the two equal clauses as different refuses the program or its OPEN statement. One that gives
*> each program a file connector of its own makes the WRITE statement of the second unsuccessful, and counts fewer
*> records.
*> The later texts have the same rule: §2014:13.18.24.3 GR12, §2023:13.18.24.4 GR12.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTX.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT XF ASSIGN TO "FMTX.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD XF IS EXTERNAL FORMAT CHARACTER DATA RECORD IS VARYING IN SIZE FROM 1.
01 XR PIC X(5).
WORKING-STORAGE SECTION.
01 ST PIC XX EXTERNAL.
01 N PIC 9 VALUE 0.
01 NE PIC Z9.
01 E PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT XF
    MOVE "HELLO" TO XR
    WRITE XR
    CALL "FMTXSUB"
    MOVE "AGAIN" TO XR
    WRITE XR
    DISPLAY "MAIN " ST
    CLOSE XF
    OPEN INPUT XF
    PERFORM UNTIL E = "Y"
        READ XF AT END MOVE "Y" TO E NOT AT END ADD 1 TO N END-READ
    END-PERFORM
    CLOSE XF
    MOVE N TO NE
    DISPLAY "RECORDS " NE
    STOP RUN.
END PROGRAM FMTX.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTXSUB.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT XF ASSIGN TO "FMTX.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD XF IS EXTERNAL FORMAT CHARACTER DATA RECORD IS VARYING IN SIZE FROM 1.
01 XR PIC X(5).
WORKING-STORAGE SECTION.
01 ST PIC XX EXTERNAL.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "WORLD" TO XR
    WRITE XR
    DISPLAY "SUB " ST
    GOBACK.
END PROGRAM FMTXSUB.
