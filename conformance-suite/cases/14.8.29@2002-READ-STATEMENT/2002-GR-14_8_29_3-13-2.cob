*>--- conformance-case
*> id: 2002-GR-14_8_29_3-13-2
*> rules: [2002-GR-14.8.29.3-13, 2014-GR-14.9.29.3-14]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> §2002:14.8.29.3 GR13: "If the number of bytes in the record that is read is greater than the maximum size specified
*> by the record description entries for file-name-1, the record is truncated on the right to the maximum size. In
*> either of these cases, the READ statement is successful". The records on the file have 30 and 3 characters. The
*> RECORD clause of the reading file description allows both sizes, and its record description has 10 characters. The
*> first READ statement gives the first 10 characters of the long record, the second the 3 of the short one, whose other
*> positions are undefined and not displayed, and the third finds the end. The first digit of the I-O status, 0, is that
*> of a successful completion.
*> A compiler that makes one of the READ statements unsuccessful displays another digit or ends. One that takes the rest
*> of the long record as further records displays KLM on the second line and no END.
*> The later text has the same rule: §2014:14.9.29.3 GR14.
*> The rule stands under ALL FORMATS: the same two records of the relative file LW are read at random through RDL.
IDENTIFICATION DIVISION.
PROGRAM-ID. READTRC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT WF ASSIGN TO "READTRC.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT RDF ASSIGN TO "READTRC.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
    SELECT LW ASSIGN TO "READTRL.DAT" ORGANIZATION IS RELATIVE.
    SELECT RDL ASSIGN TO "READTRL.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS RK
        FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD WF RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS.
01 W3 PIC X(3).
01 W30 PIC X(30).
FD RDF RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS.
01 R10 PIC X(10).
FD LW RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS.
01 L3 PIC X(3).
01 L30 PIC X(30).
FD RDL RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS.
01 RL10 PIC X(10).
WORKING-STORAGE SECTION.
01 ST PIC XX.
01 T PIC X(30).
01 RK PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT WF
    MOVE "ABCDEFGHIJKLMNOPQRSTUVWXYZ1234" TO W30
    WRITE W30
    MOVE "XYZ" TO W3
    WRITE W3
    CLOSE WF
    OPEN INPUT RDF
    READ RDF
    DISPLAY "LONG  " ST (1:1) " " R10
    READ RDF
    DISPLAY "SHORT " ST (1:1) " " R10 (1:3)
    READ RDF AT END DISPLAY "END" END-READ
    CLOSE RDF
    OPEN OUTPUT LW
    MOVE "ABCDEFGHIJKLMNOPQRSTUVWXYZ1234" TO L30
    WRITE L30
    MOVE "XYZ" TO L3
    WRITE L3
    CLOSE LW
    OPEN INPUT RDL
    MOVE 1 TO RK
    READ RDL INVALID KEY DISPLAY "NO RECORD 1" END-READ
    DISPLAY "RANDOM LONG  " ST (1:1) " " RL10
    MOVE 2 TO RK
    READ RDL INVALID KEY DISPLAY "NO RECORD 2" END-READ
    DISPLAY "RANDOM SHORT " ST (1:1) " " RL10 (1:3)
    CLOSE RDL
    STOP RUN.
