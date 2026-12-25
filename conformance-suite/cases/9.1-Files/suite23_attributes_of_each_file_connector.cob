*>--- conformance-case
*> id: suite23_attributes_of_each_file_connector
*> rules: [GR-9.1.3-p2, 2014-GR-9.1.3-p2, 2002-GR-9.1.3-p2]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-35]
*> source-format: free
*>---
*> §2023:9.1.3: a file connector's attributes "are: organization (sequential, indexed, or relative); access
*> mode (sequential, dynamic, or random); lock mode (automatic, manual, or none); locking mode (single record
*> locking, multiple record locking, or none); in an open mode (input, output, i-o, extend); sharing mode ...;
*> and whether or not it is a report file connector. It also contains information about the file position
*> indicator, the key of reference, the I-O status value, the current volume pointer, and file and record
*> locks."
*> Four connectors, each with an organization, an access mode and an open mode of its own, are used in turn:
*>   IA indexed, dynamic, input, read by its prime key;  IB indexed, dynamic, i-o, read by its alternate key;
*>   RC relative, random, i-o;                           SQ sequential, sequential, output, then input.
*> Every READ NEXT goes on from the position and the key of reference of its own connector, IB's REWRITE is
*> allowed by IB's own open mode, and each status stays what its own connector's last statement set.
*> IA and IB hold the records 1C, 2B, 3A (prime key, alternate key), so IA gives 1 2 3 and IB gives 3 2 1.
*> The last line shows IB's REWRITE, read again by the prime key.
*> The attributes of sharing and locking are shown by the tests of §2023:9.1.15 and 9.1.16.
*> Fails if one position, key of reference, open mode or status is kept for all files: the second IA line
*> would not be record 2, the second IB line not record 2, or the status line not show each file's own value. Without IB's own
*> open mode the last line would be 2B-.
*> §2014:9.1.3 p2 and §2002:9.1.3 p2 are the same rule.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ATTR.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IA ASSIGN TO "S23ATTRA.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
        RECORD KEY IS A-KEY ALTERNATE RECORD KEY IS A-ALT FILE STATUS IS ST-A.
    SELECT IB ASSIGN TO "S23ATTRB.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
        RECORD KEY IS B-KEY ALTERNATE RECORD KEY IS B-ALT FILE STATUS IS ST-B.
    SELECT RC ASSIGN TO "S23ATTRC.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
        RELATIVE KEY IS C-NUM FILE STATUS IS ST-C.
    SELECT SQ ASSIGN TO "S23ATTRD.DAT" ORGANIZATION IS SEQUENTIAL ACCESS MODE IS SEQUENTIAL
        FILE STATUS IS ST-D.
DATA DIVISION.
FILE SECTION.
FD IA.
01 A-REC.
    05 A-KEY PIC X.
    05 A-ALT PIC X.
    05 A-TXT PIC X.
FD IB.
01 B-REC.
    05 B-KEY PIC X.
    05 B-ALT PIC X.
    05 B-TXT PIC X.
FD RC.
01 C-REC PIC X(3).
FD SQ.
01 D-REC PIC X(3).
WORKING-STORAGE SECTION.
01 ST-A PIC XX VALUE "??".
01 ST-B PIC XX VALUE "??".
01 ST-C PIC XX VALUE "??".
01 ST-D PIC XX VALUE "??".
01 C-NUM PIC 9 VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT IA IB RC SQ
    MOVE "1C-" TO A-REC B-REC
    WRITE A-REC
    WRITE B-REC
    MOVE "2B-" TO A-REC B-REC
    WRITE A-REC
    WRITE B-REC
    MOVE "3A-" TO A-REC B-REC
    WRITE A-REC
    WRITE B-REC
    MOVE "R-1" TO C-REC
    WRITE C-REC
    CLOSE IA IB RC
    OPEN INPUT IA
    OPEN I-O IB RC
    READ IA NEXT RECORD AT END CONTINUE END-READ
    DISPLAY "IA " A-REC
    MOVE "A" TO B-ALT
    START IB KEY IS EQUAL TO B-ALT INVALID KEY DISPLAY "NO KEY A" END-START
    READ IB NEXT RECORD AT END CONTINUE END-READ
    DISPLAY "IB " B-REC
    MOVE "D-1" TO D-REC
    WRITE D-REC
    READ RC INVALID KEY DISPLAY "NO RECORD 1" END-READ
    DISPLAY "RC " C-REC
    READ IA NEXT RECORD AT END CONTINUE END-READ
    DISPLAY "IA " A-REC
    READ IB NEXT RECORD AT END CONTINUE END-READ
    DISPLAY "IB " B-REC
    MOVE "*" TO B-TXT
    REWRITE B-REC
    CLOSE SQ
    OPEN INPUT SQ
    READ SQ AT END DISPLAY "SQ IS EMPTY" END-READ
    DISPLAY "SQ " D-REC
    READ IA NEXT RECORD AT END CONTINUE END-READ
    DISPLAY "IA " A-REC
    READ IA NEXT RECORD AT END CONTINUE END-READ
    MOVE 5 TO C-NUM
    READ RC INVALID KEY CONTINUE END-READ
    READ IB NEXT RECORD AT END CONTINUE END-READ
    DISPLAY "IB " B-REC
    DISPLAY "STATUS " ST-A " " ST-B " " ST-C " " ST-D
    MOVE "2" TO B-KEY
    READ IB KEY IS B-KEY INVALID KEY DISPLAY "NO RECORD 2" END-READ
    DISPLAY "IB " B-REC
    CLOSE IA IB RC SQ
    STOP RUN.
