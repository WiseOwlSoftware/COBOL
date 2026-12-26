*>--- conformance-case
*> id: random_read_record_shorter_or_longer_04
*> rules: [GR-9.1.13.2-3, 2014-GR-9.1.12.1-3, 2002-GR-9.1.12.1-3]
*> accept: {from: 2002}
*> requires: [A.1-129, A.3-32, A.4.7]
*> source-format: free
*>---
*> §2023:9.1.13.2 GR3: "I-O status = 04. A READ statement is successfully executed but the physical record from the file is
*> shorter than or longer than the minimum or maximum length of records allowed for the fixed file attributes for that
*> file." §2014:9.1.12.1 GR3 and §2002:9.1.12.1 GR3 set 04 when "the length of the record being processed does not conform
*> to the fixed file attributes for that file". Here the READ statements are random ones, of a relative file.
*> W writes the records 1, 2 and 3 of 3, 15 and 7 characters. R describes the same file with records of 5 to 10 and reads
*> them by key: 04, 04 and 00, each time a successful READ, so the INVALID KEY phrase is never executed. Of the record of 3
*> only its own characters are shown, since the rest of the record area is undefined, and of the one of 15 the first 10,
*> which are all the record area holds (§2002:14.8.29.3 GR13 and §2014:14.9.29.3 GR14: "truncated on the right to the maximum size").
*> It is assumed (requires A.1-129) that no OPEN refuses the file for its organization or its record sizes. S makes the
*> file without a record, and R is open before W writes, so that a compiler which keeps the attributes in the file finds
*> none when R is opened.
*> Fails if the length of the record is compared with the bounds by a sequential READ only.
IDENTIFICATION DIVISION.
PROGRAM-ID. RNDLEN04.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT S ASSIGN TO "rndlen04.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT W ASSIGN TO "rndlen04.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS K
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL.
    SELECT R ASSIGN TO "rndlen04.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS K
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD S.
01 S-REC PIC X(4).
FD W RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS DEPENDING ON W-LEN.
01 W-REC PIC X(20).
FD R RECORD IS VARYING IN SIZE FROM 5 TO 10 CHARACTERS.
01 R-REC PIC X(10).
WORKING-STORAGE SECTION.
01 ST PIC XX.
01 W-LEN PIC 99.
01 K PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT S
    CLOSE S
    OPEN INPUT R
    OPEN I-O W
    MOVE 1 TO K
    MOVE 3 TO W-LEN
    PERFORM WRITE-P
    MOVE 2 TO K
    MOVE 15 TO W-LEN
    PERFORM WRITE-P
    MOVE 3 TO K
    MOVE 7 TO W-LEN
    PERFORM WRITE-P
    CLOSE W
    MOVE 1 TO K
    PERFORM READ-P
    DISPLAY "03 CHARACTERS " ST " " R-REC(1:3)
    MOVE 2 TO K
    PERFORM READ-P
    DISPLAY "15 CHARACTERS " ST " " R-REC
    MOVE 3 TO K
    PERFORM READ-P
    DISPLAY "07 CHARACTERS " ST " " R-REC(1:7)
    CLOSE R
    STOP RUN.
WRITE-P.
    MOVE "ABCDEFGHIJKLMNOPQRST" TO W-REC
    WRITE W-REC.
READ-P.
    MOVE "??" TO ST
    READ R
        INVALID KEY DISPLAY "INVALID KEY"
        NOT INVALID KEY DISPLAY "READ"
    END-READ.
