*>--- conformance-case
*> id: record_sequential_length_of_each_record
*> rules: [GR-12.4.5.10.3-3]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:12.4.5.10.3 GR3: "The length of each record is determined by any information the implementor may add to the record on the
*> physical storage medium (such as record length headers). The length of the record used by the COBOL programmer does not reflect
*> these additions." The three records are written with the lengths 3, 8 and 1, which the RECORD VARYING clause takes from N;
*> each READ sets N to the length of its record, so 3, 8 and 1 come back, in that order, and the first record keeps its space.
*> Fails if the additions are counted, if the records get the length of the area, or if the trailing space is lost.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23RSLEN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23RSLEN.DAT" ORGANIZATION IS RECORD SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS DEPENDING ON N.
01 R PIC X(8).
WORKING-STORAGE SECTION.
01 N PIC 9.
01 N-E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE 3 TO N
    MOVE "AB " TO R
    WRITE R
    MOVE 8 TO N
    MOVE "ABCDEFGH" TO R
    WRITE R
    MOVE 1 TO N
    MOVE "X" TO R
    WRITE R
    CLOSE F
    OPEN INPUT F
    PERFORM 3 TIMES
        MOVE 5 TO N
        READ F AT END DISPLAY "LOST" END-READ
        MOVE N TO N-E
        DISPLAY N-E " (" R (1:N) ")"
    END-PERFORM
    READ F AT END DISPLAY "AT END" END-READ
    CLOSE F
    STOP RUN.
