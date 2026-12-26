*>--- conformance-case
*> id: suite23_sequential_access_sequences
*> rules: [GR-12.4.5.5.3-2, GR-9.1.8.1-p2, 2002-GR-9.1.8-p2, 2014-GR-9.1.8-p2]
*> accept: {from: 2002}
*> requires: [A.3-34]
*> source-format: free
*>---
*> §2023:12.4.5.5.3 GR2: "If the access mode is sequential, records in the file are accessed in the sequence dictated
*> by the file organization: a) For sequential files this sequence is specified by predecessor-successor record
*> relationships established by the execution of WRITE statements when the physical file is created or extended. b)
*> For relative files this sequence is the order of ascending relative record numbers of existing records in the
*> physical file. c) For indexed files this sequence is ascending within a given key of reference according to the
*> collating sequence for that key."
*> SQ is written with 3, 1 and extended with 2: 3 1 2. The relative and the indexed file are written out of order
*> through a connector with random access and read through one with sequential access: the relative records 5 2 9
*> come as 2 5 9, and the indexed records by the prime key as 1 2 3 and, after START on the alternate key, by that
*> key, whose values run against the prime key, as 3 2 1. The keys are digits, which every sequence orders alike.
*> §2002:9.1.8, §2014:9.1.8: "any of the three access modes may be used to access the file regardless of the access
*> mode used to create the physical file": both files are created in random and read in sequential mode.
*> Fails if the order of the writing is used for a relative or an indexed file, if a sequential file is put in
*> order, or if the key of reference is not followed.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23SEQA.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQ ASSIGN TO "S23SEQAS.DAT" ORGANIZATION IS SEQUENTIAL ACCESS MODE IS SEQUENTIAL.
    SELECT RW ASSIGN TO "S23SEQAR.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
        RELATIVE KEY IS NUM.
    SELECT RR ASSIGN TO "S23SEQAR.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL.
    SELECT IW ASSIGN TO "S23SEQAI.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
        RECORD KEY IS IW-KEY ALTERNATE RECORD KEY IS IW-ALT.
    SELECT IR ASSIGN TO "S23SEQAI.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
        RECORD KEY IS IR-KEY ALTERNATE RECORD KEY IS IR-ALT.
DATA DIVISION.
FILE SECTION.
FD SQ.
01 SQ-REC PIC X(2).
FD RW.
01 RW-REC PIC X(2).
FD RR.
01 RR-REC PIC X(2).
FD IW.
01 IW-REC.
    05 IW-KEY PIC X.
    05 IW-ALT PIC X.
FD IR.
01 IR-REC.
    05 IR-KEY PIC X.
    05 IR-ALT PIC X.
WORKING-STORAGE SECTION.
01 NUM PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT SQ
    MOVE "S3" TO SQ-REC
    WRITE SQ-REC
    MOVE "S1" TO SQ-REC
    WRITE SQ-REC
    CLOSE SQ
    OPEN EXTEND SQ
    MOVE "S2" TO SQ-REC
    WRITE SQ-REC
    CLOSE SQ
    OPEN OUTPUT RW IW
    MOVE 5 TO NUM
    MOVE "R5" TO RW-REC
    WRITE RW-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    MOVE 2 TO NUM
    MOVE "R2" TO RW-REC
    WRITE RW-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    MOVE 9 TO NUM
    MOVE "R9" TO RW-REC
    WRITE RW-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    MOVE "28" TO IW-REC
    WRITE IW-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    MOVE "37" TO IW-REC
    WRITE IW-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    MOVE "19" TO IW-REC
    WRITE IW-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    CLOSE RW IW
    OPEN INPUT SQ RR IR
    PERFORM 3 TIMES
        READ SQ AT END MOVE "??" TO SQ-REC END-READ
        READ RR AT END MOVE "??" TO RR-REC END-READ
        READ IR AT END MOVE "??" TO IR-REC END-READ
        DISPLAY SQ-REC " " RR-REC " " IR-REC
    END-PERFORM
    MOVE "7" TO IR-ALT
    START IR KEY IS EQUAL TO IR-ALT INVALID KEY DISPLAY "NO KEY 7" END-START
    PERFORM 3 TIMES
        READ IR AT END MOVE "??" TO IR-REC END-READ
        DISPLAY "BY THE ALTERNATE KEY " IR-REC
    END-PERFORM
    CLOSE SQ RR IR
    STOP RUN.
