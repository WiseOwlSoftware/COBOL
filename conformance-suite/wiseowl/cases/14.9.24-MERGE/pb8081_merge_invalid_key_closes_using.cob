*>--- conformance-case
*> id: pb8081_merge_invalid_key_closes_using
*> rules: [GR-14.6.13.2-2, GR-14.9.24.4-7]
*> accept: {from: 2002}
*> source-format: free
*>---
*> A MERGE with an OUTPUT PROCEDURE that is abandoned because a key it
*> compares is not numeric leaves no USING file open. Each of them is
*> terminated "as if a CLOSE statement without optional phrases had been
*> executed", and with an output procedure "this termination is not performed
*> until after control passes the last statement in the output procedure"
*> (2023 14.9.24.4 GR7 c), which an abandoned MERGE never reaches. WiseOwl
*> COBOL closes them when the condition is set to exist, as GR6 orders for
*> EC-SORT-MERGE-SEQUENCE (docs/CONFORMANCE.md 3 D-SORT-KEY-CONTENT), and sets
*> the condition before the first RETURN, so the output procedure does not
*> run. An OPEN of a file that were still open would give 41.
>>TURN EC-DATA-INCOMPATIBLE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8081C.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT S ASSIGN TO "PB8081C.TMP".
    SELECT IN-1 ASSIGN TO "PB8081C1.DAT" FILE STATUS IS ST-1.
    SELECT IN-2 ASSIGN TO "PB8081C2.DAT" FILE STATUS IS ST-2.
DATA DIVISION.
FILE SECTION.
SD S.
01 SR.
   05 K1 PIC 9(2).
FD IN-1.
01 R1 PIC X(2).
FD IN-2.
01 R2 PIC X(2).
WORKING-STORAGE SECTION.
01 ST-1 PIC X(2).
01 ST-2 PIC X(2).
PROCEDURE DIVISION.
DECLARATIVES.
D-INC SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
D-INC-P.
    DISPLAY "CAUGHT"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT IN-1 IN-2
    MOVE "10" TO R1 WRITE R1
    MOVE "2 " TO R2 WRITE R2
    CLOSE IN-1 IN-2
    MERGE S ASCENDING KEY K1 USING IN-1 IN-2 OUTPUT PROCEDURE OP
    OPEN INPUT IN-1
    DISPLAY "OPEN " ST-1
    OPEN INPUT IN-2
    DISPLAY "OPEN " ST-2
    CLOSE IN-1 IN-2
    STOP RUN.
OP SECTION.
OP-P.
    DISPLAY "IN THE OUTPUT PROCEDURE".
