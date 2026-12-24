*>--- conformance-case
*> id: 2002-GR-9_1_12_6-5
*> rules: [2002-GR-9.1.12.6-5]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:9.1.12.6 GR5: "I-O status = 45. Record identification failure. The input-output statement was unsuccessful
*> because no record description entry was selected for processing with the FORMAT clause or the CODE-SET clause."
*> §2002:13.16.49.3 GR4: "If no record description entry is selected, the input-output operation is unsuccessful". The
*> file has a FORMAT clause and two record descriptions with SELECT WHEN; a record with the key A selects the first, one
*> with the key Z selects none. Status 45 is a fatal status, so the declarative displays it and stops the run. A WRITE
*> that takes the first description when none is selected, or that gives another status, prints another last line. The
*> test is of 2002 alone: the later texts evaluate SELECT WHEN only for a WRITE statement with the FILE phrase
*> (§2014:13.18.51.3 GR1).
IDENTIFICATION DIVISION.
PROGRAM-ID. RECID45.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FC ASSIGN TO "RECID45"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS WS-ST.
DATA DIVISION.
FILE SECTION.
FD  FC FORMAT CHARACTER DATA
    RECORD IS VARYING IN SIZE.
01  REC-A SELECT WHEN IS-A.
    05 A-KEY    PIC X.
       88 IS-A  VALUE "A".
    05 A-TEXT   PIC X(3).
01  REC-B SELECT WHEN IS-B.
    05 B-KEY    PIC X.
       88 IS-B  VALUE "B".
    05 B-TEXT   PIC X(5).
WORKING-STORAGE SECTION.
01  WS-ST PIC XX VALUE "??".
PROCEDURE DIVISION.
DECLARATIVES.
ERR-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON FC.
ERR-P.
    DISPLAY "DECL " WS-ST
    STOP RUN.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT FC
    MOVE "AXYZ" TO REC-A
    WRITE REC-A
    DISPLAY "SELECTED " WS-ST
    MOVE "ZXYZ" TO REC-A
    WRITE REC-A
    DISPLAY "NONE SELECTED, NO ERROR " WS-ST
    CLOSE FC
    STOP RUN.
