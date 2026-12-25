*>--- conformance-case
*> id: use_second_exception_name_with_its_file
*> rules: [FMT-14.9.49.2, 2014-FMT-14.9.45.1, 2002-FMT-14.8.45.1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.49.2 (§2014:14.9.45.1, §2002:14.8.45.1), format 3: the exception-name with its FILE phrase may be repeated.
*> One USE statement names EC-I-O-AT-END with F1 and EC-I-O-INVALID-KEY with F2. The second READ of F1 is at end and the READ
*> of F2 finds no record of the key 9; neither has a phrase for it, so the procedure runs for each and shows the condition.
*> Fails if the list ends after the first FILE phrase, or the second name selects no procedure.
>>TURN EC-I-O-AT-END CHECKING ON
>>TURN EC-I-O-INVALID-KEY CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. USESECND.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "usesecn1.dat"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS S1.
    SELECT F2 ASSIGN TO "usesecn2.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS RANDOM
        RECORD KEY IS K2
        FILE STATUS IS S2.
DATA DIVISION.
FILE SECTION.
FD F1.
01 R1 PIC X(3).
FD F2.
01 R2.
   05 K2 PIC X.
   05 D2 PIC X(2).
WORKING-STORAGE SECTION.
01 S1 PIC XX.
01 S2 PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
D-S SECTION.
    USE AFTER EXCEPTION CONDITION
        EC-I-O-AT-END FILE F1
        EC-I-O-INVALID-KEY FILE F2.
D-P.
    DISPLAY "PROCEDURE " FUNCTION EXCEPTION-STATUS.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT F1
    MOVE "ONE" TO R1
    WRITE R1
    CLOSE F1
    OPEN OUTPUT F2
    MOVE "1XX" TO R2
    WRITE R2
    CLOSE F2
    OPEN INPUT F1 F2
    READ F1
    DISPLAY "F1 " S1
    READ F1
    DISPLAY "F1 " S1
    MOVE "1" TO K2
    READ F2
    DISPLAY "F2 " S2
    MOVE "9" TO K2
    READ F2
    DISPLAY "F2 " S2
    CLOSE F1 F2
    STOP RUN.
