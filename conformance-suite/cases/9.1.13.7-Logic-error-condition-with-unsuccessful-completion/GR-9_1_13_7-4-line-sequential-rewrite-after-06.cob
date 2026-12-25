*>--- conformance-case
*> id: GR-9_1_13_7-4-line-sequential-rewrite-after-06
*> rules: [GR-9.1.13.7-4, GR-9.1.13.2-5]
*> accept: {from: 2023}
*> requires: [A.3-32, A.3-35, A.4.12]
*> source-format: free
*>---
*> 44 is a fatal status, after which "the implementor determines what action is
*> taken" (§2023:9.1.13.1), so the USE procedure ends with RESUME AT NEXT
*> STATEMENT. A line is written without its trailing spaces (§2023:14.9.51.4
*> GR21), so the first has 5 characters and the second 8.
*> ISO §2023:9.1.13.7 4) d) — "for a line sequential file, an attempt is made to
*> rewrite a record where an I-O status = '06' occurred while executing a read
*> on the record": 44, and the line keeps its content. A line exactly as long
*> as the record area is read whole: 00, and its rewrite succeeds.
IDENTIFICATION DIVISION.
PROGRAM-ID. LSRW06.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT O ASSIGN "lsrw06.txt" ORGANIZATION LINE SEQUENTIAL FILE STATUS S.
    SELECT I ASSIGN "lsrw06.txt" ORGANIZATION LINE SEQUENTIAL FILE STATUS S.
DATA DIVISION.
FILE SECTION.
FD O.
01 OR1 PIC X(20).
FD I.
01 IR PIC X(5).
WORKING-STORAGE SECTION.
01 S PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER ERROR PROCEDURE ON I.
D1-P.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT O
    MOVE "12345" TO OR1 WRITE OR1
    MOVE "ABCDEFGH" TO OR1 WRITE OR1
    CLOSE O
    OPEN I-O I
    READ I DISPLAY "READ 1 " S " " IR
    MOVE "vwxyz" TO IR REWRITE IR DISPLAY "REWRITE 1 " S
    READ I DISPLAY "READ 2 " S " " IR
    MOVE "zzzzz" TO IR REWRITE IR
    DISPLAY "REWRITE 2 " S
    CLOSE I
    OPEN INPUT O
    READ O DISPLAY "LINE 1 " FUNCTION TRIM(OR1)
    READ O DISPLAY "LINE 2 " FUNCTION TRIM(OR1)
    CLOSE O
    GOBACK.
END PROGRAM LSRW06.
