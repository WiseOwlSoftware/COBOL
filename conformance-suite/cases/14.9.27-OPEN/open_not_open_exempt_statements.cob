*>--- conformance-case
*> id: open_not_open_exempt_statements
*> rules: [GR-14.9.27.4-6, GR-14.9.27.4-8, GR-9.1.13.7-9]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-31, A.4.3,
*>    A.4.12]
*> source-format: free
*>---
*> Fails if one of the exempt statements needs an open file, or another one is accepted without it.
*> 14.9.27.4 GR6: when a file connector is not open no statement shall reference the file "except for a MERGE or SORT
*> statement with the USING or GIVING phrase, the COMMIT and ROLLBACK statements, a DELETE FILE statement, or an OPEN
*> statement". START and DELETE of a closed file are refused by status 47 and 49 (9.1.13.8); the exempt ones run.
IDENTIFICATION DIVISION.
PROGRAM-ID. OPNEX.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT R ASSIGN TO "opnexr.dat" ORGANIZATION RELATIVE ACCESS DYNAMIC RELATIVE KEY RK FILE STATUS ST.
    SELECT A ASSIGN TO "opnexa.dat" FILE STATUS ST.
    SELECT B ASSIGN TO "opnexb.dat" FILE STATUS ST.
    SELECT G ASSIGN TO "opnexg.dat" FILE STATUS ST.
    SELECT C ASSIGN TO "opnexc.dat" FILE STATUS ST.
    SELECT S ASSIGN TO "opnexs.tmp".
I-O-CONTROL.
    APPLY COMMIT ON C.
DATA DIVISION.
FILE SECTION.
FD R.
01 RR PIC X(2).
FD A.
01 AR PIC X(2).
FD B.
01 BR PIC X(2).
FD G.
01 GR PIC X(2).
FD C.
01 CR PIC X(2).
SD S.
01 SR.
   05 SK PIC 9.
   05 FILLER PIC X.
WORKING-STORAGE SECTION.
01 ST PIC XX.
01 RK PIC 99 VALUE 1.
PROCEDURE DIVISION.
DECLARATIVES.
IO-USE SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON
        R A B G C.
IO-USE-P.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
IO-MAIN SECTION.
    START R KEY = RK
    DISPLAY "START " ST
    DELETE R
    DISPLAY "DELETE " ST
    COMMIT
    ROLLBACK
    DISPLAY "COMMIT ROLLBACK"
    OPEN OUTPUT A
    WRITE AR FROM "1a"
    WRITE AR FROM "3a"
    CLOSE A
    OPEN OUTPUT B
    WRITE BR FROM "2b"
    CLOSE B
    MERGE S ASCENDING SK USING A B GIVING G
    OPEN INPUT G
    PERFORM 3 TIMES
        READ G
        DISPLAY GR
    END-PERFORM
    CLOSE G
    DELETE FILE G
    DISPLAY "DELETE FILE " ST
    OPEN INPUT G
    DISPLAY "OPEN " ST
    STOP RUN.
