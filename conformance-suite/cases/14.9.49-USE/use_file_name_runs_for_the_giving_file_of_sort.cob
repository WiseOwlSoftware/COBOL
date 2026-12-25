*>--- conformance-case
*> id: use_file_name_runs_for_the_giving_file_of_sort
*> rules: [GR-14.9.49.4-7]
*> accept: {from: 2023}
*> requires: [A.3-41]
*> source-format: free
*>---
*> §2023:14.9.49.4 GR7a: after a USE procedure that a SORT invoked, "the rules
*> for those statements are followed". SORT writes G as if by WRITE statements
*> (§2023:14.9.40.4 GR15b), "such that any associated USE AFTER EXCEPTION/ERROR
*> procedures are executed", and goes on with the next record and the CLOSE.
*> The sorted keys are 11, 11 and 33: the second write does not have a key
*> greater than the one before it, status 21, and the procedure of G runs once,
*> during the SORT. The record 33 is written after it and the implicit CLOSE
*> sets 00. A compiler that ends the SORT after the procedure shows no 333 and
*> AFTER 21; one whose SORT runs no procedure shows no USE line.
IDENTIFICATION DIVISION.
PROGRAM-ID. USESORTG.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT B ASSIGN TO "usesortg-b.dat".
    SELECT G ASSIGN TO "usesortg-g.dat" ORGANIZATION IS INDEXED
        ACCESS MODE IS SEQUENTIAL RECORD KEY IS GK
        FILE STATUS IS FG.
    SELECT SW ASSIGN TO "usesortg-w.tmp".
DATA DIVISION.
FILE SECTION.
FD B.
01 BR PIC X(3).
FD G.
01 GR.
   05 GK PIC XX.
   05 GD PIC X.
SD SW.
01 SR.
   05 SK PIC 99.
   05 SX PIC X.
WORKING-STORAGE SECTION.
01 FG PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER STANDARD ERROR PROCEDURE ON G.
D1-P.
    DISPLAY "USE " FG.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT B
    WRITE BR FROM "333"
    WRITE BR FROM "111"
    WRITE BR FROM "111"
    CLOSE B
    SORT SW ON ASCENDING KEY SK USING B GIVING G
    DISPLAY "AFTER " FG
    OPEN INPUT G
    PERFORM 3 TIMES
        READ G NEXT AT END DISPLAY "END"
            NOT AT END DISPLAY GR
        END-READ
    END-PERFORM
    CLOSE G
    STOP RUN.
