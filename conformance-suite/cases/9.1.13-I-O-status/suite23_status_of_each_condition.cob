*>--- conformance-case
*> id: suite23_status_of_each_condition
*> rules: [GR-9.1.13.1-p6, GR-9.1.14-L2.1]
*> accept: {from: 2023}
*> requires: [A.4.7, A.4.12, A.3-32]
*> source-format: free
*>---
*> §2023:9.1.13.1: "I-O status expresses one of the following conditions upon completion of the input-output
*> operation: - Successful completion. ... - At end. A sequential READ statement was unsuccessfully executed as
*> a result of an at end condition. - Invalid key. ... - Permanent error. The input-output statement was
*> unsuccessfully executed as the result of an error that precluded further processing of the file. Any
*> specified exception procedures are executed. ... - Logic error. ... as a result of an improper sequence of
*> input-output operations ... - Record operation conflict. ... as a result of the record being locked by
*> another file connector. - File sharing conflict. ... as a result of the file being locked by another file
*> connector."
*> Each condition is provoked once. The first digit of the status tells the condition (§2023:9.1.13.2 to
*> 9.1.13.9), and the USE procedure of the file is executed for every unsuccessful one, since no statement has
*> a phrase for it: 1 at end, 2 invalid key, 3 permanent error (a file that is not present), 4 logic error (a
*> WRITE in the input mode), 5 a locked record, 6 a file open for no other. After the two fatal ones, 3 and 4,
*> RESUME goes on with the next statement. The conditions that an implementor specifies, and a record content
*> that does not conform (its character set is the implementor's), are not shown.
*> suite23_permanent_error_stays_in_effect shows that a permanent error remains in effect.
*> Fails if a condition sets a status of another class, or if the USE procedure is not executed for it.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23COND.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FA ASSIGN TO "S23COND.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS NUM FILE STATUS IS ST
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL.
    SELECT FB ASSIGN TO "S23COND.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS NUM FILE STATUS IS ST
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL.
    SELECT FN ASSIGN TO "S23CONDN.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD FA.
01 A-REC PIC X(3).
FD FB.
01 B-REC PIC X(3).
FD FN.
01 N-REC PIC X(3).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
01 NUM PIC 9 VALUE 1.
01 USED PIC X(3) VALUE "NO ".
PROCEDURE DIVISION.
DECLARATIVES.
USE-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON FA FB FN.
USE-P.
    MOVE "YES" TO USED
    IF ST(1:1) = "3" OR ST(1:1) = "4"
        RESUME AT NEXT STATEMENT
    END-IF.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT FA
    MOVE "ONE" TO A-REC
    WRITE A-REC
    PERFORM SHOW-ST
    CLOSE FA
    OPEN INPUT FA
    READ FA NEXT RECORD
    READ FA NEXT RECORD
    PERFORM SHOW-ST
    MOVE 7 TO NUM
    READ FA
    PERFORM SHOW-ST
    WRITE A-REC.
AFTER-LOGIC.
    PERFORM SHOW-ST
    CLOSE FA
    OPEN INPUT FN.
AFTER-PERMANENT.
    PERFORM SHOW-ST
    OPEN I-O FA FB
    MOVE 1 TO NUM
    READ FA WITH LOCK
    READ FB WITH LOCK
    PERFORM SHOW-ST
    CLOSE FA FB
    OPEN INPUT SHARING WITH NO OTHER FA
    OPEN INPUT FB
    PERFORM SHOW-ST
    CLOSE FA
    STOP RUN.
SHOW-ST.
    DISPLAY "CLASS " ST(1:1) " USE " USED
    MOVE "NO " TO USED.
