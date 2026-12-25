*>--- conformance-case
*> id: ec_i_o_permanent_error_of_a_record_too_long
*> rules: [GR-14.6.13.1.6-T13.57]
*> accept: {from: 2023}
*> requires: [A.4.12]
*> source-format: free
*>---
*> §2023:14.6.13.1.6 Table 13: "EC-I-O-PERMANENT-ERROR | Fatal | I-O status "3x"". The status is 34 here: "A READ
*> statement is unsuccessfully executed because the records are variable in length because of an OCCURS DEPENDING ON
*> clause in the record in the associated record description entry and the associated DEPENDING ON item contains a value
*> that makes the number of bytes in the record exceed the value specified or implied by the file description entry"
*> (§2023:9.1.13.6 GR4b). The record has a count of 9, and nine characters after it are more than the 6 bytes of the
*> file description entry. The declarative of the condition runs and RESUME goes on. A compiler that raises the
*> condition for the status 35 of an absent file alone does not run it.
>>TURN EC-I-O-PERMANENT-ERROR CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. M17PE34.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FW ASSIGN TO "M17PE34.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL FILE STATUS IS ST.
    SELECT FR ASSIGN TO "M17PE34.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS NUM
        FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD FW RECORD IS VARYING IN SIZE FROM 1 TO 6 CHARACTERS.
01 W-REC PIC X(6).
FD FR RECORD IS VARYING IN SIZE FROM 1 TO 6 CHARACTERS.
01 R-REC.
    05 R-COUNT PIC 9.
    05 R-CHAR PIC X OCCURS 0 TO 5 TIMES DEPENDING ON R-COUNT.
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "--".
01 NUM PIC 9 VALUE 1.
PROCEDURE DIVISION.
DECLARATIVES.
D-1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-I-O-PERMANENT-ERROR.
D-1-P.
    DISPLAY ST " " FUNCTION EXCEPTION-STATUS
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT FW
    MOVE "9ABCDE" TO W-REC
    WRITE W-REC
    CLOSE FW
    OPEN INPUT FR
    DISPLAY "OPEN " ST
    READ FR
    DISPLAY "AFTER THE READ"
    STOP RUN.
