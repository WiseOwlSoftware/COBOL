*>--- conformance-case
*> id: record_varying_bounds_44
*> rules: [GR-9.1.13.7-4, GR-14.9.35.4-20, GR-14.9.51.4-14, 2014-GR-9.1.12.6-4, 2014-GR-14.9.33.3-19,
*>    2014-GR-14.9.47.3-15, 2002-GR-9.1.12.6-4, 2002-GR-14.8.33.3-19, 2002-GR-14.8.47.3-14,
*>    GR-14.9.35.4-18, 2002-GR-14.8.33.3-17, 2014-GR-14.9.33.3-17,
*>    GR-9.1.13.1-p6]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-35, A.4.12]
*> source-format: free
*>---
*> §2014:9.1.12.6 GR4a: 44 when "an attempt is made to write or rewrite a record that is larger than the largest or smaller
*> than the smallest record allowed by the RECORD IS VARYING clause of the associated file-name". §2014:14.9.33.3 GR19: the
*> record "shall not be larger than the largest or smaller than the smallest number of bytes allowed by the RECORD IS VARYING
*> clause", and "If this rule is violated, the execution of the REWRITE statement is unsuccessful and the I-O status in the
*> rewrite file connector is set to '44'."
*> The clause allows 2 through 6 bytes and LEN, its DEPENDING ON item, gives the length of the record written. 1 and 7 are
*> 44 and change nothing; 2 and 6 are 00. The action after a fatal status is the implementor's (§2014:9.1.12), so the USE
*> procedure leaves by RESUME. A successful READ sets LEN to the length of the record read; LEN is 9 before it.
IDENTIFICATION DIVISION.
PROGRAM-ID. VARY44.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "vary44.dat"
        ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
        RELATIVE KEY IS RK
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS DEPENDING ON LEN.
01 R PIC X(6).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 RK PIC 9(2).
01 LEN PIC 9(2).
01 LEN-ED PIC Z9.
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
    MOVE 1 TO RK
    MOVE "ABCDEF" TO R
    DISPLAY "WRITE 1 BYTE"
    MOVE 1 TO LEN
    WRITE R
    DISPLAY "WRITE 7 BYTES"
    MOVE 7 TO LEN
    WRITE R
    MOVE "ABCDEF" TO R
    MOVE 2 TO LEN
    WRITE R
    DISPLAY "WRITE 2 BYTES " FS
    MOVE 2 TO RK
    MOVE "GHIJKL" TO R
    MOVE 6 TO LEN
    WRITE R
    DISPLAY "WRITE 6 BYTES " FS
    CLOSE F
    OPEN I-O F
    MOVE 1 TO RK
    MOVE "MNOPQR" TO R
    DISPLAY "REWRITE 1 BYTE"
    MOVE 1 TO LEN
    REWRITE R
    DISPLAY "REWRITE 7 BYTES"
    MOVE 7 TO LEN
    REWRITE R
    PERFORM READ-ONE
    MOVE "MNOPQR" TO R
    MOVE 6 TO LEN
    REWRITE R
    DISPLAY "REWRITE 6 BYTES " FS
    PERFORM READ-ONE
    MOVE "STUVWX" TO R
    MOVE 2 TO LEN
    REWRITE R
    DISPLAY "REWRITE 2 BYTES " FS
    PERFORM READ-ONE
    CLOSE F
    STOP RUN.
READ-ONE.
    MOVE 9 TO LEN
    READ F
    MOVE LEN TO LEN-ED
    DISPLAY "READ " FS LEN-ED " " R (1:LEN).
