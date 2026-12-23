*>--- conformance-case
*> id: pb8294-checking-of-a-clause-subscript-2002
*> rules: [2002-GR-7.2.19.3-4, 2002-GR-13.16.36.3-7]
*> accept: {from: 2002, until: 2002}
*> source-format: free
*>---
*> kb/Work PB8294. A COBOL-2002 clause may name its operand with a subscript
*> that activates a function, written here with the word FUNCTION omitted.
*> The statement that refers to the table, or to the file, evaluates it, so
*> the checking of the condition the function propagates is that statement's
*> (2002:7.2.19.3 GR4: TURN enables checking "for the procedure division
*> statements" that follow). PROCEDURE is the USE procedure; it completes
*> normally and the statement goes on (2002:14.5.12.1.3 2)). COUNTS (1) is
*> 2, so the table has two occurrences.
IDENTIFICATION DIVISION.
FUNCTION-ID. GIVES.
DATA DIVISION.
LINKAGE SECTION.
01 N PIC 9.
01 R PIC 9.
PROCEDURE DIVISION USING N RETURNING R RAISING EC-USER-A.
P1.
    MOVE N TO R
    GOBACK RAISING EXCEPTION EC-USER-A.
END FUNCTION GIVES.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB8294B.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION GIVES.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "pb8294.dat"
        FILE STATUS IS STATUSES(GIVES(3)).
DATA DIVISION.
FILE SECTION.
FD F.
01 F-RECORD PIC X(4).
WORKING-STORAGE SECTION.
01 COUNTERS.
   05 COUNTS PIC 9 OCCURS 3 VALUE 2.
01 RESULTS.
   05 STATUSES PIC XX OCCURS 3 VALUE "??".
01 ITEMS.
   05 ITEM-9 PIC 9 OCCURS 1 TO 3 DEPENDING ON COUNTS(GIVES(1)).
PROCEDURE DIVISION.
DECLARATIVES.
TAKES SECTION.
    USE AFTER EXCEPTION CONDITION EC-USER-A.
TP.
    DISPLAY "PROCEDURE".
END DECLARATIVES.
MAIN SECTION.
P1.
    MOVE "78" TO ITEMS
    DISPLAY "OFF"
    DISPLAY ITEMS.
>>TURN EC-USER-A CHECKING ON
P2.
    DISPLAY "ON"
    DISPLAY ITEMS
    OPEN OUTPUT F.
>>TURN EC-USER-A CHECKING OFF
P3.
    DISPLAY RESULTS
    CLOSE F
    STOP RUN.
END PROGRAM PB8294B.
