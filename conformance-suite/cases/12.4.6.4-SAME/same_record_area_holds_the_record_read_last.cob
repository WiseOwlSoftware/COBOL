*>--- conformance-case
*> id: same_record_area_holds_the_record_read_last
*> rules: [GR-12.4.6.4.4-2, 2014-GR-12.4.6.3-2, 2002-GR-12.3.6.3-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:12.4.6.4.4 GR2 (§2014:12.4.6.3 GR2 and §2002:12.3.6.3 GR2 the same): "A logical record in the shared memory area is a logical record of each file
*> open in the output mode and of the most recently-read file open in the input mode. This is equivalent to an implicit
*> redefinition of the area with records aligned on the leftmost byte position." FA and FB are open for input at the same time.
*> After each READ of the one file, the record description of the other shows the record just read, aligned at the left.
*> Fails if each file has its own area, or if the shorter record is aligned at the right.
IDENTIFICATION DIVISION.
PROGRAM-ID. S14SAREA.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FA ASSIGN TO "S14SARA.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT FB ASSIGN TO "S14SARB.DAT" ORGANIZATION IS SEQUENTIAL.
I-O-CONTROL.
    SAME RECORD AREA FOR FA FB.
DATA DIVISION.
FILE SECTION.
FD FA.
01 A-REC PIC X(4).
FD FB.
01 B-REC PIC X(2).
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT FA
    MOVE "ABCD" TO A-REC
    WRITE A-REC
    MOVE "EFGH" TO A-REC
    WRITE A-REC
    CLOSE FA
    OPEN OUTPUT FB
    MOVE "12" TO B-REC
    WRITE B-REC
    CLOSE FB
    OPEN INPUT FA FB
    READ FA AT END DISPLAY "LOST" END-READ
    DISPLAY "READ FA: B-REC " B-REC
    READ FB AT END DISPLAY "LOST" END-READ
    DISPLAY "READ FB: A-REC " A-REC (1:2)
    READ FA AT END DISPLAY "LOST" END-READ
    DISPLAY "READ FA: B-REC " B-REC
    CLOSE FA FB
    STOP RUN.
