*>--- conformance-case
*> id: suite23_record_length_of_two_types
*> rules: [GR-9.1.7.2-p3]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.1.7.2: "Two types of sequential files are recognized. In record sequential files the length of each
*> record is determined by any information the implementor may add to the record on the physical storage medium
*> (such as record length headers). The length of the record used by the COBOL programmer does not reflect
*> these additions. In line sequential files the length of each record is determined by the number of
*> characters between the preceding line delimiter and the following line delimiter".
*> The same records of 3, 8 and 5 characters are written to a record sequential and to a line sequential file.
*> In the reading the item of the DEPENDING phrase holds the length of each record: 3, 8, 5 in both files,
*> with no header and no delimiter counted.
*> Fails if a header or a delimiter is counted (4 or 7 for the first record), or if every record has the
*> length of the longest one (8).
IDENTIFICATION DIVISION.
PROGRAM-ID. S23RLEN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RS ASSIGN TO "S23RLENR.DAT" ORGANIZATION IS RECORD SEQUENTIAL FILE STATUS IS ST.
    SELECT LS ASSIGN TO "S23RLENL.DAT" ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD RS RECORD IS VARYING IN SIZE FROM 1 TO 9 CHARACTERS DEPENDING ON LEN.
01 RS-REC PIC X(9).
FD LS RECORD IS VARYING IN SIZE FROM 1 TO 9 CHARACTERS DEPENDING ON LEN.
01 LS-REC PIC X(9).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
01 LEN PIC 9 VALUE 0.
01 LEN-ED PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT RS LS
    MOVE 3 TO LEN
    MOVE "PQR" TO RS-REC LS-REC
    PERFORM WRITE-BOTH
    MOVE 8 TO LEN
    MOVE "ABCDEFGH" TO RS-REC LS-REC
    PERFORM WRITE-BOTH
    MOVE 5 TO LEN
    MOVE "VWXYZ" TO RS-REC LS-REC
    PERFORM WRITE-BOTH
    CLOSE RS LS
    OPEN INPUT RS LS
    PERFORM 3 TIMES
        READ RS AT END DISPLAY "RS HAS ENDED" END-READ
        MOVE LEN TO LEN-ED
        DISPLAY "RECORD" LEN-ED " " RS-REC(1:LEN)
    END-PERFORM
    PERFORM 3 TIMES
        READ LS AT END DISPLAY "LS HAS ENDED" END-READ
        MOVE LEN TO LEN-ED
        DISPLAY "LINE  " LEN-ED " " LS-REC(1:LEN)
    END-PERFORM
    READ RS AT END DISPLAY "RECORD END " ST END-READ
    READ LS AT END DISPLAY "LINE   END " ST END-READ
    CLOSE RS LS
    STOP RUN.
WRITE-BOTH.
    WRITE RS-REC
    WRITE LS-REC.
