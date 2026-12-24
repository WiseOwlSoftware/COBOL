*>--- conformance-case
*> id: suite23_status_34_occurs_depending
*> rules: [GR-9.1.13.6-4]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.1.13.6: "I-O status = 34, A permanent error exists because of a boundary violation: a) An attempt is
*> made to write outside the externally-defined boundaries of a physical sequential file. The implementor
*> specifies the manner in which these boundaries are defined. b) A READ statement is unsuccessfully executed
*> because the records are variable in length because of an OCCURS DEPENDING ON clause in the record in the
*> associated record description entry and the associated DEPENDING ON item contains a value that makes the
*> number of bytes in the record exceed the value specified or implied by the file description entry."
*> The case b) is shown; the boundaries of a) are the implementor's, and no program can name one. FW writes the
*> records 5ABCDE and 9ABCDE, FR reads them with an occurs depending table of at most 5 characters: with the
*> count 5 the record has 6 bytes, the maximum of the file description entry, and is read; with the count 9
*> it would have 10. The status is a fatal one, so the USE procedure that shows it ends the run unit.
*> Fails if the second READ is accepted (READ 9), or if it sets another status than 34.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ST34.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FW ASSIGN TO "S23ST34.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
    SELECT FR ASSIGN TO "S23ST34.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD FW RECORD IS VARYING IN SIZE FROM 1 TO 6 CHARACTERS.
01 W-REC PIC X(6).
FD FR RECORD IS VARYING IN SIZE FROM 1 TO 6 CHARACTERS.
01 R-REC.
    05 R-COUNT PIC 9.
    05 R-CHAR PIC X OCCURS 0 TO 5 TIMES DEPENDING ON R-COUNT.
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
    MOVE "5ABCDE" TO W-REC
    WRITE W-REC
    MOVE "9ABCDE" TO W-REC
    WRITE W-REC
    CLOSE FW
    OPEN INPUT FR
    PERFORM 2 TIMES
        READ FR AT END DISPLAY "END OF FILE" END-READ
        DISPLAY "READ " R-COUNT(1:1) " " ST
    END-PERFORM
    CLOSE FR
    STOP RUN.
