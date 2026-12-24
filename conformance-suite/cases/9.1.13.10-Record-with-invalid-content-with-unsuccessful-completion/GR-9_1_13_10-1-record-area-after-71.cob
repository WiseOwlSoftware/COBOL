*>--- conformance-case
*> id: GR-9_1_13_10-1-record-area-after-71
*> rules: [GR-9.1.13.10-1]
*> accept: {from: 2023}
*> requires: [A.3-32, A.3-35]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: X"09" outside the file's character set is WiseOwl's
*> implementor-defined determination (DOC-A.1-115).
*> ISO §2023:9.1.13.10 1) — "The write or rewrite operation was unsuccessful and
*> the record area remains unchanged." The area is compared after a refused
*> WRITE FROM (its MOVE is done first) and a refused REWRITE.
IDENTIFICATION DIVISION.
PROGRAM-ID. LSAREA71.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT O ASSIGN "lsarea71.txt" ORGANIZATION LINE SEQUENTIAL FILE STATUS S.
DATA DIVISION.
FILE SECTION.
FD O.
01 OR1 PIC X(3).
WORKING-STORAGE SECTION.
01 S PIC XX.
01 W PIC X(3) VALUE "A-B".
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER ERROR PROCEDURE ON O.
D1-P.
    CONTINUE.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    MOVE X"09" TO W(2:1)
    OPEN OUTPUT O
    MOVE "XYZ" TO OR1 WRITE OR1
    WRITE OR1 FROM W
    DISPLAY "WRITE " S WITH NO ADVANCING PERFORM SHOW-AREA
    CLOSE O
    OPEN I-O O
    READ O
    MOVE W TO OR1
    REWRITE OR1
    DISPLAY "REWRITE " S WITH NO ADVANCING PERFORM SHOW-AREA
    CLOSE O
    OPEN INPUT O
    READ O DISPLAY "LINE " OR1
    CLOSE O
    GOBACK.
SHOW-AREA.
    IF OR1 = W DISPLAY " UNCHANGED" ELSE DISPLAY " CHANGED" END-IF.
END PROGRAM LSAREA71.
