*>--- conformance-case
*> id: suite23_sequential_rewrite_in_place
*> rules: [GR-9.1.7.2-p2]
*> accept: {from: 2023}
*> requires: [A.3-32, A.3-35]
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.1.7.2: "logical records that are mapped to physical records on a sequential physical file on
*> randomly accessible mass storage may be updated in place. When this technique is used, the replacing
*> physical record shall have the same size as the original physical record."
*> Three records of 2, 4 and 3 characters are written. The second is read and replaced by one of the same
*> size: the third is read next, and a new reading shows the two others and their sizes unchanged. Then a
*> record of 4 characters is to replace the third, of 3: the REWRITE is unsuccessful with the status 44
*> (§2023:14.9.35.4 GR16, §2023:9.1.13.7 item 4), which the USE procedure of the file shows. The status is a
*> fatal one, so the procedure ends the run unit (§2023:9.1.13.1).
*> Fails if the replaced record goes to the end of the file, if it moves or cuts another record, or if a
*> record of another size is accepted (REPLACED BY ANOTHER SIZE).
IDENTIFICATION DIVISION.
PROGRAM-ID. S23RWIP.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23RWIP.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 6 CHARACTERS DEPENDING ON LEN.
01 F-REC PIC X(6).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
01 LEN PIC 9 VALUE 0.
01 LEN-ED PIC Z9.
PROCEDURE DIVISION.
DECLARATIVES.
USE-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
USE-P.
    DISPLAY "USE " ST
    STOP RUN.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT F
    MOVE 2 TO LEN
    MOVE "AA" TO F-REC
    WRITE F-REC
    MOVE 4 TO LEN
    MOVE "BBBB" TO F-REC
    WRITE F-REC
    MOVE 3 TO LEN
    MOVE "CCC" TO F-REC
    WRITE F-REC
    CLOSE F
    OPEN I-O F
    PERFORM READ-F
    PERFORM READ-F
    MOVE "bbbb" TO F-REC(1:4)
    MOVE 4 TO LEN
    REWRITE F-REC
    DISPLAY "REWRITE " ST
    PERFORM READ-F
    CLOSE F
    OPEN I-O F
    PERFORM READ-F 3 TIMES
    MOVE "CCCC" TO F-REC(1:4)
    MOVE 4 TO LEN
    REWRITE F-REC
    DISPLAY "REPLACED BY ANOTHER SIZE " ST
    CLOSE F
    STOP RUN.
READ-F.
    READ F AT END DISPLAY "END OF FILE" END-READ
    MOVE LEN TO LEN-ED
    DISPLAY "READ " LEN-ED " " F-REC(1:LEN).
