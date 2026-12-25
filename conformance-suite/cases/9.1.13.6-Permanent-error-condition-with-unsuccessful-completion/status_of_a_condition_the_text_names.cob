*>--- conformance-case
*> id: status_of_a_condition_the_text_names
*> rules: [GR-9.1.13.6-1, GR-9.1.13.11-1]
*> accept: {from: 2023}
*> requires: [A.3-32, A.4.7, A.4.12]
*> source-format: free
*>---
*> §2023:9.1.13.6 GR1: "I-O status = 30. A permanent error exists and no further information is available concerning the
*> input-output operation."
*> §2023:9.1.13.11 GR1, of the status values that begin with 9: "This condition shall not duplicate any other condition
*> specified by another I-O status value."
*> Neither value applies where the text names the condition and gives it a value of its own, so a choice between applicable
*> values (§2023:9.1.13.1) cannot give one of them. Five such conditions, each with its own value:
*>   ABSENT      OPEN INPUT of a file that is not present, not optional: 35 (§2023:9.1.13.6 GR5).
*>   NOT OPEN    READ of a file that is not open: 47 (§2023:9.1.13.7 GR7).
*>   SHARING     OPEN of a file that is open SHARING WITH NO OTHER: 61 (§2023:9.1.13.9 GR1).
*>   LOCKED      READ of a record that another file connector has locked: 51 (§2023:9.1.13.8 GR1).
*>   NO RECORD   random READ of a record that does not exist: 23 (§2023:9.1.13.5 GR3a).
*> 35 and 47 are fatal, so the USE procedure ends with RESUME.
*> Which condition has 30, and whether a 9x condition exists, is the implementor's and is not shown.
*> Fails if one of the five is reported as 30 or with a value that begins with 9.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23KNOWN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FN ASSIGN TO "S23KNOWN.NON" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
    SELECT FA ASSIGN TO "S23KNOWN.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
        RELATIVE KEY IS NUM SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS ST.
    SELECT FB ASSIGN TO "S23KNOWN.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
        RELATIVE KEY IS NUM SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD FN.
01 N-REC PIC X(4).
FD FA.
01 A-REC PIC X(4).
FD FB.
01 B-REC PIC X(4).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
01 NUM PIC 9.
PROCEDURE DIVISION.
DECLARATIVES.
USE-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON FN FA FB.
USE-P.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN INPUT FN.
    DISPLAY "ABSENT " ST.
    READ FN.
    DISPLAY "NOT OPEN " ST.
    MOVE 1 TO NUM.
    OPEN OUTPUT FA.
    MOVE "ONE" TO A-REC.
    WRITE A-REC.
    CLOSE FA.
    OPEN I-O SHARING WITH NO OTHER FA.
    OPEN I-O FB.
    DISPLAY "SHARING " ST.
    CLOSE FA.
    OPEN I-O FA.
    OPEN I-O FB.
    READ FA WITH LOCK.
    READ FB WITH LOCK.
    DISPLAY "LOCKED " ST.
    MOVE 7 TO NUM.
    READ FB.
    DISPLAY "NO RECORD " ST.
    CLOSE FA FB.
    STOP RUN.
