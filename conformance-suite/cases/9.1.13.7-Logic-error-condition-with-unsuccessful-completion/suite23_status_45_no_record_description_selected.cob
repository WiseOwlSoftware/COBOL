*>--- conformance-case
*> id: suite23_status_45_no_record_description_selected
*> rules: [GR-9.1.13.7-5, 2002-GR-9.1.12.6-5, SR-13.18.51.3-6,
*>    2014-SR-13.18.51.2-6, 2002-SR-13.16.49.2-6]
*> accept: {from: 2002}
*> requires: [A.4.8]
*> source-format: free
*>---
*> §2023:9.1.13.7: "I-O status = 45. Record identification failure. The input-output statement was unsuccessful
*> because no record description entry was selected for processing with the FORMAT clause or the CODE-SET
*> clause."
*> The file has a FORMAT clause and two record description entries with a SELECT WHEN clause: a record with the
*> tag A or B is selected. FW writes the records with the tags B and Z through an entry that takes any other
*> tag; FR selects an entry for the first, none for the second, so its second READ is unsuccessful. The status
*> is a fatal one, so the USE procedure shows it and ends the run unit.
*> Fails if the record Z is read with some entry (READ Z), or if another status is set.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ST45.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FW ASSIGN TO "S23ST45.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
    SELECT FR ASSIGN TO "S23ST45.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD FW RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS FORMAT CHARACTER DATA.
01 WA-REC SELECT WHEN WA-TRUE.
    05 WA-TAG PIC X.
        88 WA-TRUE VALUE "A".
    05 WA-TXT PIC X(4).
01 WO-REC SELECT WHEN OTHER.
    05 WO-TAG PIC X.
    05 WO-TXT PIC X(4).
FD FR RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS FORMAT CHARACTER DATA.
01 RA-REC SELECT WHEN RA-TRUE.
    05 RA-TAG PIC X.
        88 RA-TRUE VALUE "A".
    05 RA-TXT PIC X(4).
01 RB-REC SELECT WHEN RB-TRUE.
    05 RB-TAG PIC X.
        88 RB-TRUE VALUE "B".
    05 RB-TXT PIC X(4).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
PROCEDURE DIVISION.
DECLARATIVES.
USE-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON FR.
USE-P.
    DISPLAY "USE " ST
    STOP RUN.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT FW
    MOVE "BTWO " TO WO-REC
    WRITE WO-REC
    MOVE "ZNONE" TO WO-REC
    WRITE WO-REC
    CLOSE FW
    OPEN INPUT FR
    PERFORM 2 TIMES
        READ FR AT END DISPLAY "END OF FILE" END-READ
        DISPLAY "READ " RB-TAG " " RB-TXT " " ST
    END-PERFORM
    CLOSE FR
    STOP RUN.
