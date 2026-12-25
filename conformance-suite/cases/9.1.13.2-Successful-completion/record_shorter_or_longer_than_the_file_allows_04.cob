*>--- conformance-case
*> id: record_shorter_or_longer_than_the_file_allows_04
*> rules: [GR-9.1.13.2-3, 2014-GR-9.1.12.1-3, 2002-GR-9.1.12.1-3]
*> accept: {from: 2002}
*> requires: [A.1-129]
*> source-format: free
*>---
*> §2023:9.1.13.2: "I-O status = 04. A READ statement is successfully executed but the physical record from the file
*> is shorter than or longer than the minimum or maximum length of records allowed for the fixed file attributes for
*> that file."
*> W writes records of 3, 7, 15, 5 and 10 characters. R describes the same file with records of 5 to 10. The first is
*> shorter than 5 and the third longer than 10: 04, and AT END is not taken. The others, two of them exactly at a
*> bound, are 00. Of the record of 3 only its own characters are shown, since the rest of the record area is undefined,
*> and the one of 15 is truncated on the right to 10 (§2023:14.9.30.4 GR14).
*> §2014:9.1.12.1 GR3 and §2002:9.1.12.1 GR3 set 04 when "the length of the record being processed does not conform to
*> the fixed file attributes for that file".
*> It is assumed (requires A.1-129) that the OPEN of R does not refuse the file for its other record sizes.
*> Fails if one bound is not checked, if a record at a bound is taken for one outside, or if 04 is taken for a failure.
IDENTIFICATION DIVISION.
PROGRAM-ID. RECLEN04.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT W ASSIGN TO "reclen04.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
    SELECT R ASSIGN TO "reclen04.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD W RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS DEPENDING ON W-LEN.
01 W-REC PIC X(20).
FD R RECORD IS VARYING IN SIZE FROM 5 TO 10 CHARACTERS.
01 R-REC PIC X(10).
WORKING-STORAGE SECTION.
01 ST PIC XX.
01 W-LEN PIC 99.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT W
    MOVE 3 TO W-LEN
    PERFORM WRITE-P
    MOVE 7 TO W-LEN
    PERFORM WRITE-P
    MOVE 15 TO W-LEN
    PERFORM WRITE-P
    MOVE 5 TO W-LEN
    PERFORM WRITE-P
    MOVE 10 TO W-LEN
    PERFORM WRITE-P
    CLOSE W
    OPEN INPUT R
    PERFORM READ-P
    DISPLAY "03 CHARACTERS " ST " " R-REC(1:3)
    PERFORM READ-P
    DISPLAY "07 CHARACTERS " ST " " R-REC(1:7)
    PERFORM READ-P
    DISPLAY "15 CHARACTERS " ST " " R-REC
    PERFORM READ-P
    DISPLAY "05 CHARACTERS " ST " " R-REC(1:5)
    PERFORM READ-P
    DISPLAY "10 CHARACTERS " ST " " R-REC
    CLOSE R
    STOP RUN.
WRITE-P.
    MOVE "ABCDEFGHIJKLMNOPQRST" TO W-REC
    WRITE W-REC.
READ-P.
    MOVE "??" TO ST
    READ R
        AT END DISPLAY "AT END"
        NOT AT END DISPLAY "READ"
    END-READ.
