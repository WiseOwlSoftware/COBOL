*>--- conformance-case
*> id: sequential_rewrite_other_size_44
*> rules: [GR-9.1.13.7-4, GR-14.9.35.4-16, 2014-GR-9.1.12.6-4, 2014-GR-14.9.33.3-16, 2002-GR-9.1.12.6-4,
*>    2002-GR-14.8.33.3-16, 2002-GR-9.1.7.1-p2, 2014-GR-9.1.7.1-p2,
*>    GR-14.9.35.4-1]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-35, A.4.12]
*> source-format: free
*>---
*> §2014:14.9.33.3 GR16 (sequential files): when the number of bytes in "the record referenced by record-name-1 is not equal
*> to the number of bytes in the record being replaced, the execution of the REWRITE statement is unsuccessful and the I-O
*> status in the rewrite file connector is set to '44'." §2014:9.1.12.6 GR4b says the same of the status.
*> The clause allows 2 through 6 bytes and LEN, its DEPENDING ON item, gives the length of the record. A record of 4 bytes
*> is rewritten with 3 bytes, with 5 bytes (both allowed by the clause, both 44) and with 4 bytes (00); each REWRITE follows
*> its own successful READ, so 43 never applies. The records the 44s name are unchanged.
*> The action after a fatal status is the implementor's (§2014:9.1.12), so the USE procedure leaves by RESUME.
IDENTIFICATION DIVISION.
PROGRAM-ID. SEQRW44.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "seqrw44.dat"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS DEPENDING ON LEN.
01 R PIC X(6).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 LEN PIC 9(2).
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
D1-P.
    DISPLAY "USE " FS
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
M1.
    OPEN OUTPUT F
    MOVE 4 TO LEN
    MOVE "AAAA" TO R
    WRITE R
    MOVE "BBBB" TO R
    WRITE R
    MOVE "CCCC" TO R
    WRITE R
    CLOSE F
    OPEN I-O F
    PERFORM READ-ONE
    DISPLAY "REWRITE 3 BYTES"
    MOVE "XXXXXX" TO R
    MOVE 3 TO LEN
    REWRITE R
    PERFORM READ-ONE
    DISPLAY "REWRITE 5 BYTES"
    MOVE "XXXXXX" TO R
    MOVE 5 TO LEN
    REWRITE R
    PERFORM READ-ONE
    MOVE "DDDD" TO R
    MOVE 4 TO LEN
    REWRITE R
    DISPLAY "REWRITE 4 BYTES " FS
    CLOSE F
    OPEN INPUT F
    PERFORM READ-ONE
    PERFORM READ-ONE
    PERFORM READ-ONE
    CLOSE F
    STOP RUN.
READ-ONE.
    READ F
    DISPLAY "READ " FS " " R (1:4).
